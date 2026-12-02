import Foundation

/// 按 SendKey 前缀解析推送入口（逻辑对齐 serverchan-sdk）：
///   scx-<uid>-<token>  → Server酱 Max   : https://<uid>.max.ft07.com/<key>.send
///   sctp<uid>t<token>  → Server酱³(SC3) : https://<uid>.push.ft07.com/send/<key>.send
///   其余（SCT…）        → Server酱Turbo : https://sctapi.ftqq.com/<key>.send
///
/// 注意：Max 的 key 区分大小写，不要做大小写转换。
func resolveUrl(_ key: String) -> String {
    let k = key.trimmingCharacters(in: .whitespacesAndNewlines)

    if k.hasPrefix("scx-") {
        let regex = try! NSRegularExpression(pattern: "^scx-([1-9][0-9]{0,19})-(.+)$", options: [])
        if let match = regex.firstMatch(in: k, options: [], range: NSRange(location: 0, length: k.utf16.count)),
           let uidRange = Range(match.range(at: 1), in: k) {
            let uid = k[uidRange]
            return "https://\(uid).max.ft07.com/\(k).send"
        }
        fatalError("Invalid sendkey format for \"scx-\" (expected scx-<uid>-<token>).")
    }

    if k.hasPrefix("sctp") {
        let regex = try! NSRegularExpression(pattern: "^sctp(\\d+)t", options: [])
        if let match = regex.firstMatch(in: k, options: [], range: NSRange(location: 0, length: k.utf16.count)),
           let numRange = Range(match.range(at: 1), in: k) {
            let num = k[numRange]
            return "https://\(num).push.ft07.com/send/\(k).send"
        }
        fatalError("Invalid sendkey format for \"sctp\".")
    }

    return "https://sctapi.ftqq.com/\(k).send"
}

func sc_send(text: String, desp: String = "", key: String = "[SENDKEY]") -> String {
    let urlString = resolveUrl(key)

    guard let url = URL(string: urlString) else {
        print("Invalid URL")
        return ""
    }
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
    let postdata = "text=\(text)&desp=\(desp)"
    request.httpBody = postdata.data(using: .utf8)
    
    let semaphore = DispatchSemaphore(value: 0)
    var result = ""
    
    let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
        if let error = error {
            print("Error: \(error)")
        } else if let data = data {
            result = String(data: data, encoding: .utf8) ?? ""
        }
        semaphore.signal()
    }
    task.resume()
    semaphore.wait()
    
    return result
}

let data = try! String(contentsOfFile: "\(FileManager.default.currentDirectoryPath)/../.env", encoding: .utf8)
let lines = data.components(separatedBy: .newlines)
var key = ""
for line in lines {
    if line.hasPrefix("SENDKEY=") {
        key = line.replacingOccurrences(of: "SENDKEY=", with: "")
        break
    }
}

let ret = sc_send(text: "主人服务器宕机了 via swift", desp: "第一行\n\n第二行", key: key)
print(ret)