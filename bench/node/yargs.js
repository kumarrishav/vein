import yargs from 'yargs'
import { hideBin } from 'yargs/helpers'
yargs(hideBin(process.argv)).scriptName('greeter').command('greet [name]', 'Say hello', y => y.positional('name', { default: 'you' }).option('loud', { alias: 'l', type: 'boolean', describe: 'Shout' }), a => { const t = `Hello, ${a.name}!`; console.log(a.loud ? t.toUpperCase() : t) }).command('list', 'List', {}, () => console.log('Hello English')).demandCommand(1).strict().parse()
