#!/bin/bash

function sc_send() {
    local text=$1
    local desp=$2
    local key=$3

    postdata="text=$text&desp=$desp"
    opts=(
        "--header" "Content-type: application/x-www-form-urlencoded"
        "--data" "$postdata"
    )

    # 按 key 前缀选择推送入口（逻辑对齐 serverchan-sdk）：
    #   scx-<uid>-<token>  → Server酱 Max   : https://<uid>.max.ft07.com/<key>.send
    #   sctp<uid>t<token>  → Server酱³(SC3) : https://<uid>.push.ft07.com/send/<key>.send
    #   其余（SCT…）        → Server酱Turbo : https://sctapi.ftqq.com/<key>.send
    # 注意：Max 的 key 区分大小写，不要做大小写转换。
    if [[ "$key" =~ ^scx-([1-9][0-9]{0,19})-(.+)$ ]]; then
        uid=${BASH_REMATCH[1]}
        url="https://${uid}.max.ft07.com/${key}.send"
    elif [[ "$key" =~ ^sctp([0-9]+)t ]]; then
        # 使用正则表达式提取数字部分
        num=${BASH_REMATCH[1]}
        url="https://${num}.push.ft07.com/send/${key}.send"
    elif [[ "$key" == scx-* || "$key" == sctp* ]]; then
        echo "[serverchan] SendKey 前缀是 scx-/sctp 但格式非法。" >&2
        return 2
    else
        url="https://sctapi.ftqq.com/${key}.send"
    fi


    # 使用动态生成的 url 发送请求
    result=$(curl -X POST -s -o /dev/null -w "%{http_code}" "$url" "${opts[@]}")
    echo "$result"
}

# 读取配置文件。用脚本自身位置定位，不依赖调用者的 $PWD。
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/../.env"
if [ ! -f "$ENV_FILE" ]; then
    echo "[shell] 找不到 $ENV_FILE" >&2
    exit 1
fi
data=$(cat "$ENV_FILE")
eval "$data"

# 调用sc_send函数
ret=$(sc_send '主人服务器宕机了 via shell' $'第一行\n\n第二行' "$SENDKEY")
echo "$ret"

