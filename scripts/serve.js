const http = require('http');
const fs = require('fs');
const path = require('path');
const file = path.resolve(__dirname, '../site-index.html');
http.createServer((req, res) => {
  if (req.url.startsWith('/debug')) {
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end('<body style="font:40px monospace"><script>document.body.textContent=innerWidth+\' x \'+innerHeight+\' dpr \'+devicePixelRatio</script></body>');
    return;
  }
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
  fs.createReadStream(file).pipe(res);
}).listen(8137, () => console.log('serving on 8137'));
