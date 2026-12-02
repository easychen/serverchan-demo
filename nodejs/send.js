const https = require('https');
const querystring = require('querystring');
const fs = require('fs');
const path = require('path');

const data = require('dotenv').parse(fs.readFileSync( path.join(__dirname, '../.env') ));
const key = data.SENDKEY;

(async () => {
    const ret = await sc_send('主人服务器宕机了 via JS', "第一行\n\n第二行", key);
    console.log(ret);
})();

async function sc_send(text, desp = '', key = '[SENDKEY]') {
    const postData = querystring.stringify({ text, desp });
    // 按 sendkey 前缀选择推送入口（逻辑对齐 serverchan-sdk）：
    //   scx-<uid>-<token>  → Server酱 Max   : https://<uid>.max.ft07.com/<key>.send
    //   sctp<uid>t<token>  → Server酱³(SC3) : https://<uid>.push.ft07.com/send/<key>.send
    //   其余（SCT…）        → Server酱Turbo : https://sctapi.ftqq.com/<key>.send
    // 注意：Max 的 key 区分大小写，scx- 分支不要加 /i。
    const url = resolveUrl(key);

    // 不要把 url 打印出来：路径里含 SendKey，等同推送凭证。
    const response = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Content-Length': Buffer.byteLength(postData)
      },
      body: postData
    });
  
    const data = await response.text();
    return data;
  }

function resolveUrl(key) {
    const k = String(key).trim();

    if (k.startsWith('scx-')) {
        const m = k.match(/^scx-([1-9][0-9]{0,19})-(.+)$/);
        if (!m) {
            throw new Error('Invalid sendkey format for "scx-" (expected scx-<uid>-<token>).');
        }
        return `https://${m[1]}.max.ft07.com/${k}.send`;
    }

    if (k.startsWith('sctp')) {
        const m = k.match(/^sctp(\d+)t/);
        if (!m) {
            throw new Error('Invalid sendkey format for "sctp".');
        }
        return `https://${m[1]}.push.ft07.com/send/${k}.send`;
    }

    return `https://sctapi.ftqq.com/${k}.send`;
}