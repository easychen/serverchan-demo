import os
import requests
import re

def resolve_url(sendkey):
    """按 SendKey 前缀解析推送入口（逻辑对齐 serverchan-sdk）。

    scx-<uid>-<token>  → Server酱 Max   : https://<uid>.max.ft07.com/<key>.send
    sctp<uid>t<token>  → Server酱³(SC3) : https://<uid>.push.ft07.com/send/<key>.send
    其余（SCT…）        → Server酱Turbo : https://sctapi.ftqq.com/<key>.send

    注意：Max 的 key 区分大小写，不要做大小写转换。
    """
    key = str(sendkey).strip()

    if key.startswith('scx-'):
        match = re.match(r'^scx-([1-9][0-9]{0,19})-(.+)$', key)
        if not match:
            raise ValueError('Invalid sendkey format for "scx-" (expected scx-<uid>-<token>).')
        return f'https://{match.group(1)}.max.ft07.com/{key}.send'

    if key.startswith('sctp'):
        match = re.match(r'^sctp(\d+)t', key)
        if not match:
            raise ValueError('Invalid sendkey format for "sctp".')
        return f'https://{match.group(1)}.push.ft07.com/send/{key}.send'

    return f'https://sctapi.ftqq.com/{key}.send'


def sc_send(sendkey, title, desp='', options=None):
    if options is None:
        options = {}
    url = resolve_url(sendkey)
    params = {
        'title': title,
        'desp': desp,
        **options
    }
    headers = {
        'Content-Type': 'application/json;charset=utf-8'
    }
    response = requests.post(url, json=params, headers=headers)
    result = response.json()
    return result


data = {}
with open(os.path.join(os.path.dirname(__file__), '..', '.env'), 'r') as f:
    for line in f:
        key, value = line.strip().split('=')
        data[key] = value
key = data['SENDKEY']

ret = sc_send(key, '主人服务器宕机了 via python', '第一行\n\n第二行')
print(ret)