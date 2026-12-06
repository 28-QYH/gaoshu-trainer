const fs = require('fs');
const s = fs.readFileSync('app/src/com/gaoshu/trainer/MainActivity.java', 'utf8');
const start = s.indexOf('BRIDGE_JS =');
const end = s.indexOf('private class Bridge', start);
const body = s.slice(start, end);
const parts = [];
const re = /"((?:[^"\\]|\\.)*)"/g;
let m;
while ((m = re.exec(body))) {
  parts.push(eval('"' + m[1] + '"'));
}
const js = parts.join('');
fs.writeFileSync('build/bridge.js', js);
console.log(js);