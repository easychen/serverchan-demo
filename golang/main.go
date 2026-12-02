package main

import (
	"fmt"
	"io/ioutil"
	"net/http"
	"net/url"
	"regexp"
	"strings"
)

func main() {
	data, err := ioutil.ReadFile("../.env")
	if err != nil {
		fmt.Println(err)
		return
	}

	env := string(data)
	m, err := parseEnv(env)
	if err != nil {
		fmt.Println(err)
		return
	}

	key := m["SENDKEY"]

	ret := scSend("主人服务器宕机了 via go", "第一行\n\n第二行", key)
	fmt.Println(ret)
}

func parseEnv(env string) (map[string]string, error) {
	m := make(map[string]string)
	lines := strings.Split(env, "\n")
	for _, line := range lines {
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}
		parts := strings.Split(line, "=")
		if len(parts) != 2 {
			return nil, fmt.Errorf("Invalid .env format")
		}
		key := strings.TrimSpace(parts[0])
		value := strings.TrimSpace(parts[1])
		m[key] = value
	}
	return m, nil
}

func resolveUrl(key string) (string, error) {
	key = strings.TrimSpace(key)

	// 按 sendkey 前缀选择推送入口（逻辑对齐 serverchan-sdk）：
	//   scx-<uid>-<token>  → Server酱 Max   : https://<uid>.max.ft07.com/<key>.send
	//   sctp<uid>t<token>  → Server酱³(SC3) : https://<uid>.push.ft07.com/send/<key>.send
	//   其余（SCT…）        → Server酱Turbo : https://sctapi.ftqq.com/<key>.send
	// 注意：Max 的 key 区分大小写，不要做大小写转换。
	if strings.HasPrefix(key, "scx-") {
		re := regexp.MustCompile(`^scx-([1-9][0-9]{0,19})-(.+)$`)
		matches := re.FindStringSubmatch(key)
		if len(matches) > 2 {
			return fmt.Sprintf("https://%s.max.ft07.com/%s.send", matches[1], key), nil
		}
		return "", fmt.Errorf(`invalid sendkey format for "scx-" (expected scx-<uid>-<token>)`)
	}

	if strings.HasPrefix(key, "sctp") {
		re := regexp.MustCompile(`^sctp(\d+)t`)
		matches := re.FindStringSubmatch(key)
		if len(matches) > 1 {
			return fmt.Sprintf("https://%s.push.ft07.com/send/%s.send", matches[1], key), nil
		}
		return "", fmt.Errorf(`invalid sendkey format for "sctp"`)
	}

	return fmt.Sprintf("https://sctapi.ftqq.com/%s.send", key), nil
}

func scSend(text string, desp string, key string) string {
	data := url.Values{}
	data.Set("text", text)
	data.Set("desp", desp)

	apiUrl, err := resolveUrl(key)
	if err != nil {
		return err.Error()
	}

	client := &http.Client{}
	req, err := http.NewRequest("POST", apiUrl, strings.NewReader(data.Encode()))
	if err != nil {
		return err.Error()
	}

	req.Header.Set("Content-Type", "application/x-www-form-urlencoded")

	resp, err := client.Do(req)
	if err != nil {
		return err.Error()
	}
	defer resp.Body.Close()

	body, err := ioutil.ReadAll(resp.Body)
	if err != nil {
		return err.Error()
	}

	return string(body)
}
