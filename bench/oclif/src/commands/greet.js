import { Args, Command, Flags } from '@oclif/core'
export default class Greet extends Command {
  static description = 'Say hello'
  static args = { name: Args.string({ default: 'you', description: 'Who' }) }
  static flags = { loud: Flags.boolean({ char: 'l', description: 'Shout' }) }
  async run() { const { args, flags } = await this.parse(Greet); const t = `Hello, ${args.name}!`; this.log(flags.loud ? t.toUpperCase() : t) }
}
