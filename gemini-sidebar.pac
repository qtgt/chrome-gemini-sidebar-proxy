// 给 Chrome 用的 PAC：Google 系域名走本地代理，别的直连。
// 端口在 chrome-gemini-pac.ps1 里用 -Proxy 改，这里留的是默认值。
function FindProxyForURL(url, host) {
    var googleHosts = [
        "google.com", "googleapis.com", "gstatic.com", "googlevideo.com",
        "googleusercontent.com", "youtube.com", "ytimg.com"
    ];
    for (var i = 0; i < googleHosts.length; i++) {
        var d = googleHosts[i];
        if (host === d || shExpMatch(host, "*." + d)) {
            return "PROXY 127.0.0.1:8080";
        }
    }
    return "DIRECT";
}
