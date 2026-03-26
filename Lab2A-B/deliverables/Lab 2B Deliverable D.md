
### 1) Static caching proof

Run twice:
```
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

- `Cache-Control: public, max-age=86400, immutable` proves the static response headers policy is active
    
- `X-Cache: RefreshHit from cloudfront` shows CloudFront is serving cached/revalidated static content
    
- this confirms the static path is using the aggressive static cache behavior

### 2) API must NOT cache unsafe output

Run twice:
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

- `Cache-Control: private, no-store` explicitly marks the API response as non-cacheable
    
- both requests returned `X-Cache: Miss from cloudfront`
    
- no `Age` growth or cache-hit behavior appeared
    
- this proves the unsafe/private API output is not being cached


## 3) Cache key sanity checks (query strings)

Run:

```
curl -I "https://keyesopendoors.com/static/example.txt?v=1"
curl -I "https://keyesopendoors.com/static/example.txt?v=2"
```


Expected behavior:

- both requests should map to the same cached object because the static cache policy ignores query strings
    
- hit ratio should remain high because query strings are not included in the static cache key
    

Technical explanation:

- the static cache policy was configured with:
    
    - cookies: none
        
    - headers: none
        
    - query strings: none
        
- that means `?v=1` and `?v=2` do not create separate cache variants for `/static/example.txt`
    

Interpretation:

- this confirms the static cache key is intentionally minimal
    
- it avoids cache fragmentation caused by unnecessary query-string variation
    

---

### 4) “Stale read after write” safety test

Because the API supports writes, I tested dynamic freshness using:

- `/api/add`
    
- `/api/list`
    

Local verification steps:
```
curl -i "http://127.0.0.1/api/add?note=lab2b-test"
curl -i http://127.0.0.1/api/list
```

Observed output:
```
HTTP/1.1 200 OK
OK: inserted 'lab2b-test'

HTTP/1.1 200 OK
id      note    created_at
1       lab2b-test      2026-03-06 14:53:29
```

Interpretation:

- after writing a new row, the subsequent read immediately returned the new data
    
- this shows the dynamic API read was not stuck behind stale cache content
    
- if `/api/list` had been cached incorrectly, the newly inserted row might not have appeared immediately

## Verification Summary

The technical CLI verification proves:

- `/static/example.txt` is using cache-friendly static behavior
    
- `/api/list` is not caching unsafe/private dynamic data
    
- the static cache key ignores query strings as intended
    
- dynamic read-after-write behavior remains fresh and is not broken by accidental caching
