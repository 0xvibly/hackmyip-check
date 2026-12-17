# hackmyip check

Is my IP clean? One line in your terminal:

```sh
curl -fsSL https://hackmyip.com/check | sh
```

It prints your public IP, its network, whether the address is on a spam or abuse blocklist and a CGNAT hint, then a report link you can share. Works on macOS, Linux and WSL. No root, nothing installed, nothing written to disk.

## Sample output

A real run on 16 December 2026 (against the staging site; the IP is masked here):

```
+---------------------------------------------------------+
| hackmyip.com check                                      |
+---------------------------------------------------------+
| IP          1.165.7.x                                   |
| ASN         AS3462 Chunghwa Telecom Data Communication  |
|             Business Group                              |
| Network     ISP (home or office line)                   |
| Purity      Clean: an ISP network, on none of 8         |
|             blocklists                                  |
| Blocklists  none of 8 lists                             |
| CGNAT       Not visible from outside:                   |
|             hackmyip.com/cgnat                          |
+---------------------------------------------------------+
Report (30 days): https://hackmyip.com/r/<your-report-id>
How each line is made: https://hackmyip.com/ip-purity#how
```

## What it checks

| Line | How it is made |
|---|---|
| IP | The public address your connection arrives from. |
| ASN, Network | The autonomous system of that address, checked against lists of hosting networks (including the open [bad-asn-list](https://github.com/brianhama/bad-asn-list)), VPN providers and mobile carriers. Anything else counts as an ISP. An estimate from the network, not a proxy database. |
| Purity | A rule, not a score: **flagged** = on a blocklist; **mixed** = a hosting or VPN network; **clean** = an ISP or mobile network on no blocklist; **partly checked** = no blocklist could be checked (IPv6). |
| Blocklists | DNS blocklist lookups for IPv4 addresses. A list that refuses to answer is left out of the count, never counted as "not listed". |
| CGNAT | "Likely" for mobile carriers. If `traceroute` is installed, the script also looks for a hop in 100.64.0.0/10 (the shared range carrier-grade NAT uses) among the first 4 hops. |

Not checked: whether a particular AI, streaming or payment site lets you in.

## What the script does

1. One HTTPS request to `https://hackmyip.com/api/purity?format=sh&report=1` (`--proto '=https' --tlsv1.2`). It sends nothing but the request itself, so the only thing the site learns is the address you connect from.
2. If `traceroute` is installed: `traceroute -n -q 1 -w 1 -m 4 1.1.1.1`.
3. It prints the box with `printf`, using only POSIX tools (`sed`, `awk`, `fold`, `head`).

The report at `hackmyip.com/r/<id>` keeps a masked address (the last part hidden), the network and the result for 30 days, then it is deleted.

Read the script before you run it: [`check.sh`](check.sh), or `curl -fsSL https://hackmyip.com/check.sh`. This file is the exact script hackmyip.com serves; a daily check in this repo fails if the two ever differ.

## More

- In the browser, with WebRTC and time zone too: [hackmyip.com/ip-purity](https://hackmyip.com/ip-purity?utm_source=github&utm_medium=hackmyip-check)
- VPN leak test: [hackmyip.com/vpn-test](https://hackmyip.com/vpn-test?utm_source=github&utm_medium=hackmyip-check)
- The data and API terms: [hackmyip.com/terms](https://hackmyip.com/terms)

## License

The script is MIT licensed (see [LICENSE](LICENSE)).
