<?php

$data = parse_ini_file(__DIR__ . '/../.env');
$key = $data['SENDKEY'];

$ret = sc_send('主人服务器宕机了 via PHP', "第一行\n\n第二行", $key);
echo $ret;

function sc_send($text, $desp = '', $key = '[SENDKEY]')
{
    $postdata = http_build_query(array( 'text' => $text, 'desp' => $desp ));
    $url = resolve_url($key);

    $opts = array('http' =>
    array(
        'method'  => 'POST',
        'header'  => 'Content-type: application/x-www-form-urlencoded',
        'content' => $postdata));

    $context  = stream_context_create($opts);
    return $result = file_get_contents($url, false, $context);

}

/**
 * 按 SendKey 前缀解析推送入口（逻辑对齐 serverchan-sdk）：
 *   scx-<uid>-<token>  → Server酱 Max   : https://<uid>.max.ft07.com/<key>.send
 *   sctp<uid>t<token>  → Server酱³(SC3) : https://<uid>.push.ft07.com/send/<key>.send
 *   其余（SCT…）        → Server酱Turbo : https://sctapi.ftqq.com/<key>.send
 *
 * 注意：Max 的 key 区分大小写，不要做大小写转换。
 */
function resolve_url($key)
{
    $key = trim($key);

    if (strpos($key, 'scx-') === 0) {
        if (!preg_match('/^scx-([1-9][0-9]{0,19})-(.+)$/', $key, $matches)) {
            throw new InvalidArgumentException(
                'Invalid sendkey format for "scx-" (expected scx-<uid>-<token>).');
        }
        return "https://{$matches[1]}.max.ft07.com/{$key}.send";
    }

    if (strpos($key, 'sctp') === 0) {
        if (!preg_match('/^sctp(\d+)t/', $key, $matches)) {
            throw new InvalidArgumentException('Invalid sendkey format for "sctp".');
        }
        return "https://{$matches[1]}.push.ft07.com/send/{$key}.send";
    }

    return "https://sctapi.ftqq.com/{$key}.send";
}
