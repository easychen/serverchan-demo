using System;
using System.IO;
using System.Net.Http;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

class Program
{
    static async Task Main(string[] args)
    {
        string data = File.ReadAllText(Path.Combine(Directory.GetCurrentDirectory(), "../.env"));
        var key = data.Split('=')[1].Trim();

        var ret = await ScSend("主人服务器宕机了", "第一行\n\n第二行", key);
        Console.WriteLine(ret);
    }

    static async Task<string> ScSend(string text, string desp = "", string key = "[SENDKEY]")
    {
        var postData = $"text={Uri.EscapeDataString(text)}&desp={Uri.EscapeDataString(desp)}";
        // 按 sendkey 前缀选择推送入口（逻辑对齐 serverchan-sdk）：
        //   scx-<uid>-<token>  → Server酱 Max   : https://<uid>.max.ft07.com/<key>.send
        //   sctp<uid>t<token>  → Server酱³(SC3) : https://<uid>.push.ft07.com/send/<key>.send
        //   其余（SCT…）        → Server酱Turbo : https://sctapi.ftqq.com/<key>.send
        // 注意：Max 的 key 区分大小写，不要做大小写转换。
        var url = ResolveUrl(key);

        var httpClient = new HttpClient();
        var request = new HttpRequestMessage(HttpMethod.Post, url);
        request.Content = new StringContent(postData, Encoding.UTF8, "application/x-www-form-urlencoded");

        var response = await httpClient.SendAsync(request);
        var responseStream = await response.Content.ReadAsStreamAsync();
        var reader = new StreamReader(responseStream);

        return await reader.ReadToEndAsync();
    }

    static string ResolveUrl(string key)
    {
        var k = (key ?? "").Trim();

        if (k.StartsWith("scx-"))
        {
            var match = Regex.Match(k, @"^scx-([1-9][0-9]{0,19})-(.+)$");
            if (!match.Success)
            {
                throw new ArgumentException("Invalid sendkey format for \"scx-\" (expected scx-<uid>-<token>).");
            }
            return $"https://{match.Groups[1].Value}.max.ft07.com/{k}.send";
        }

        if (k.StartsWith("sctp"))
        {
            var match = Regex.Match(k, @"^sctp(\d+)t");
            if (!match.Success)
            {
                throw new ArgumentException("Invalid sendkey format for \"sctp\".");
            }
            return $"https://{match.Groups[1].Value}.push.ft07.com/send/{k}.send";
        }

        return $"https://sctapi.ftqq.com/{k}.send";
    }
}