import { Command } from 'commander'
const p = new Command('greeter').version('0.1.0').description('Greets people')
p.command('greet').description('Say hello').argument('[name]', 'Who', 'you').option('-l, --loud', 'Shout').action((n, o) => { const t = `Hello, ${n}!`; console.log(o.loud ? t.toUpperCase() : t) })
p.command('list').description('List').action(() => console.log('Hello English'))
p.parse()
