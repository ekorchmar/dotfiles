import type { Register } from 'claude-code'
import { ART } from './art'

// Drawn as coloured block characters: WezTerm cannot show Claude Code's Image element. Yet.
export const register: Register = on => {
  on('ui.render', { component: 'Welcome' }, ($, e) => {
    const { Box, Text } = $.ui.resolve(e)
    const { version, model, plan, cwd } = e.props
    return (
      <Box flexDirection="row">
        <Box flexDirection="column" paddingX={2}>
          {ART.map(row => (
            <Box flexDirection="row">
              {row.map(([text, color, backgroundColor]) => (
                <Text color={color ?? undefined} backgroundColor={backgroundColor ?? undefined}>
                  {text}
                </Text>
              ))}
            </Box>
          ))}
        </Box>
        <Box flexDirection="column" justifyContent="center">
          <Text bold>Claude Code v{version}</Text>
          <Text dimColor>{[model, plan].filter(Boolean).join(' · ')}</Text>
          <Text dimColor>{cwd}</Text>
        </Box>
      </Box>
    )
  })
}
