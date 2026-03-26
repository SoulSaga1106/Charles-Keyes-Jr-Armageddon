Correctness Proof (CLI Evidence)
### A) `curl -I` Outputs

#### 1) `/static/example.txt` — must show cache hit behavior

```bash
curl -I https://keyesopendoors.com/static/example.txt
curl -I https://keyesopendoors.com/static/example.txt
```

Observed output:

```
HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Content-Length: 32
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16
Content-Disposition: inline; filename=example.txt
Last-Modified: Fri, 06 Mar 2026 14:32:29 GMT
Date: Fri, 06 Mar 2026 15:11:47 GMT
Cache-Control: public, max-age=86400, immutable
ETag: "1772807549.386801-32-2921991042"
X-Cache: RefreshHit from cloudfront
Via: 1.1 a147f9c60c162e36df3586fdd9c01478.cloudfront.net (CloudFront)
X-Amz-Cf-Pop: PHL51-P1
X-Amz-Cf-Id: TaC7dadDcIhLZ3w66NFlGrYsPHNZjLmIjOXwmFoM-w2nNG5DT47rUQ==

HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Content-Length: 32
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16
Content-Disposition: inline; filename=example.txt
Last-Modified: Fri, 06 Mar 2026 14:32:29 GMT
Date: Fri, 06 Mar 2026 15:11:47 GMT
Cache-Control: public, max-age=86400, immutable
ETag: "1772807549.386801-32-2921991042"
X-Cache: RefreshHit from cloudfront
Via: 1.1 52f91163dc9b412469bf709634e4afca.cloudfront.net (CloudFront)
X-Amz-Cf-Pop: PHL51-P1
X-Amz-Cf-Id: d56GDvy_1UR6enSrjizDtqglbsCjyURVYrdni3m_v5bs0E800SbL5g==
```

Interpretation:

- `/static/example.txt` returned `200 OK`
    
- `Cache-Control: public, max-age=86400, immutable` proves the static response headers policy is attached
    
- `X-Cache: RefreshHit from cloudfront` shows CloudFront is serving cached/revalidated content for the static object

## 2) `/api/list` — must NOT cache unsafe content

```
curl -i https://keyesopendoors.com/api/list | sed -n '1,30p'
curl -i https://keyesopendoors.com/api/list | sed -n '1,30p'
```

Observed output:

```
HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Content-Length: 52
Connection: keep-alive
Date: Fri, 06 Mar 2026 22:46:11 GMT
Cache-Control: private, no-store
Server: Werkzeug/2.2.3 Python/3.7.16
X-Cache: Miss from cloudfront
Via: 1.1 e681dabd190d3783884c0bade3bdc5ca.cloudfront.net (CloudFront)
X-Amz-Cf-Pop: PHL51-P1
X-Amz-Cf-Id: RiBS6K5OpKPt8yRypmNp7NosPTSP2VwDPUQBWrlXYeeYfVV9TraiLw==

id      note    created_at
1       lab2b-test      2026-03-06 14:53:29

HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Content-Length: 52
Connection: keep-alive
Date: Fri, 06 Mar 2026 22:46:12 GMT
Cache-Control: private, no-store
Server: Werkzeug/2.2.3 Python/3.7.16
X-Cache: Miss from cloudfront
Via: 1.1 33529157e9445af08b5b7d15e72166ea.cloudfront.net (CloudFront)
X-Amz-Cf-Pop: PHL51-P1
X-Amz-Cf-Id: Qv4XTAmJ_uTjgZAHAosVG0fCT4OLZmt77H64uIN-zmuIrem_tyOMxw==

id      note    created_at
1       lab2b-test      2026-03-06 14:53:29
```

Interpretation:

- `/api/list` returned `Cache-Control: private, no-store`
    
- both requests were `X-Cache: Miss from cloudfront`
    
- no cache hit behavior appeared
    
- this proves the unsafe/private API response is not being cached


### B) Explanation

#### What is my cache key for `/api/*` and why?

For `/api/*`, caching is disabled by setting TTL values to 0 and using no cookies, no headers, and no query strings in the cache key. I used this design because API responses may be dynamic, private, or user-specific, so disabling caching is the safest default and helps prevent stale responses or cross-user data leaks.

#### What am I forwarding to origin and why?

For `/api/*`, I forward viewer request details to the origin using AWS’s managed `AllViewer` origin request policy. I did this so the application can still receive the request context it may need, such as headers, cookies, and query strings, while keeping those values out of the cache key and avoiding unsafe cache behavior at CloudFront.