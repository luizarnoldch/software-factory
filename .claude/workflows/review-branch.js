export const meta = {
  name: 'review-branch',
  description: 'Revisa la rama actual desde varios ángulos y verifica cada hallazgo antes de informar',
  whenToUse: 'Antes de fusionar un cambio grande o delicado. Lanza hasta 6 agentes.',
  phases: [
    { title: 'Revisar', detail: 'un agente por ángulo' },
    { title: 'Verificar', detail: 'intenta refutar los hallazgos de cada ángulo' },
  ],
}

// Uso: /review-branch            compara con main
//      /review-branch "develop"  compara con otra rama
const base = typeof args === 'string' && args.trim() ? args.trim() : 'main'

const ANGLES = [
  { key: 'corrección', agentType: 'code-reviewer', focus: 'resultados incorrectos, casos límite y errores sin tratar' },
  { key: 'seguridad', agentType: 'security-auditor', focus: 'vulnerabilidades explotables y fallos de autorización' },
  { key: 'pruebas', agentType: 'code-reviewer', focus: 'comportamiento nuevo sin cubrir y pruebas que no fallarían aunque el código estuviera mal' },
]

const FINDINGS = {
  type: 'object',
  required: ['findings'],
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        required: ['file', 'line', 'problem', 'scenario'],
        properties: {
          file: { type: 'string' },
          line: { type: 'integer' },
          problem: { type: 'string' },
          scenario: { type: 'string', description: 'Entrada o estado concreto que produce el fallo' },
        },
      },
    },
  },
}

const VERDICTS = {
  type: 'object',
  required: ['verdicts'],
  properties: {
    verdicts: {
      type: 'array',
      items: {
        type: 'object',
        required: ['index', 'real', 'reason'],
        properties: { index: { type: 'integer' }, real: { type: 'boolean' }, reason: { type: 'string' } },
      },
    },
  },
}

const results = await pipeline(
  ANGLES,
  angle =>
    agent(`Revisa el diff "git diff ${base}...HEAD". Céntrate solo en: ${angle.focus}.`, {
      label: angle.key,
      phase: 'Revisar',
      agentType: angle.agentType,
      schema: FINDINGS,
    }),
  async (review, angle) => {
    if (!review) return { angle: angle.key, error: 'la revisión no terminó' }
    const { findings } = review
    if (!findings.length) return { angle: angle.key, confirmed: [], discarded: 0 }

    const numbered = findings.map((finding, index) => ({ index, ...finding }))
    const check = await agent(
      `Intenta refutar cada hallazgo leyendo el código. Marca real=true solo si has comprobado que el escenario produce el fallo. Devuelve un veredicto por índice.\n\n${JSON.stringify(numbered)}`,
      { label: `verificar ${angle.key}`, phase: 'Verificar', agentType: 'code-reviewer', schema: VERDICTS },
    )
    // Sin veredicto no significa refutado: se informa aparte.
    const verdictOf = index => check?.verdicts.find(verdict => verdict.index === index)
    return {
      angle: angle.key,
      confirmed: findings.filter((_, i) => verdictOf(i)?.real),
      unverified: findings.filter((_, i) => !verdictOf(i)),
      discarded: findings.filter((_, i) => verdictOf(i)?.real === false).length,
    }
  },
)

return results.map((result, i) => result ?? { angle: ANGLES[i].key, error: 'el ángulo falló' })
