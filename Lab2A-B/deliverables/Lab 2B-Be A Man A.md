Lab 2B-Honors — Origin-Driven Caching
### Honors Goal
Implement safe caching for dynamic web/API where:
- if origin responds with `Cache-Control: public, s-maxage=30, max-age=0`, CloudFront caches for 30 seconds
- if origin responds with `Cache-Control: private, no-store`, CloudFront does not cache
- the cache key includes only what truly varies the response
- correctness is proven with `X-Cache`, `Age`, and app-visible response evidence

---

## Honors App Changes

### Public endpoint (cacheable)
Path:
- `/api/public-feed`

Behavior:
- returns changing origin data:
  - `server_time_utc`
  - `message_of_the_minute`

Response header:
```text
Cache-Control: public, s-maxage=30, max-age=0
```

## Honors Terraform Summary

### Managed Cache Policy Used

Resource:

- `data.aws_cloudfront_cache_policy.lochearn_use_origin_cache_headers01`
    

Managed policy name:

- `UseOriginCacheControlHeaders`
    

Purpose:

- CloudFront honors the origin’s `Cache-Control` header for `/api/public-feed`
    

### Honors CloudFront Behavior

Path pattern:

- `/api/public-feed`
    

Attached policies:

- `data.aws_cloudfront_cache_policy.lochearn_use_origin_cache_headers01`
    
- `data.aws_cloudfront_origin_request_policy.lochearn_orp_all_viewer_except_host01`
    

Purpose:

- public feed is cached only when the origin explicitly allows it
    

### Safe API Default Still Preserved

Path pattern:

- `/api/*`
    

Attached policies:

- `aws_cloudfront_cache_policy.lochearn_cache_api_disabled01`
    
- `data.aws_cloudfront_origin_request_policy.lochearn_orp_all_viewer01`
    

Purpose:

- all other API responses remain non-cached by default
    

---

## Honors Verification

### 1) Prove CloudFront honors origin Cache-Control

#### First request = MISS

curl -i https://keyesopendoors.com/api/public-feed | sed -n '1,20p'

Observed:

- `HTTP/1.1 200 OK`
    
- `Cache-Control: public, s-maxage=30, max-age=0`
    
- `X-Cache: Miss from cloudfront`
    

Body:

server_time_utc 2026-03-06T22:44:11.326912Z  
message_of_the_minute   minute-20260306-2244

Interpretation:

- origin returned cacheable headers
    
- CloudFront fetched fresh content from origin
    

#### Second request within 30 seconds = HIT

curl -i https://keyesopendoors.com/api/public-feed | sed -n '1,20p'

Observed:

- `HTTP/1.1 200 OK`
    
- `Cache-Control: public, s-maxage=30, max-age=0`
    
- `X-Cache: Hit from cloudfront`
    

Body remained identical:

server_time_utc 2026-03-06T22:44:11.326912Z  
message_of_the_minute   minute-20260306-2244

Interpretation:

- CloudFront cached the public-feed response
    
- second request was served from cache
    

#### After 35 seconds = MISS again

sleep 35  
curl -i https://keyesopendoors.com/api/public-feed | sed -n '1,20p'

Observed:

- `HTTP/1.1 200 OK`
    
- `Cache-Control: public, s-maxage=30, max-age=0`
    
- `X-Cache: Miss from cloudfront`
    

Updated body:

server_time_utc 2026-03-06T22:44:47.115360Z  
message_of_the_minute   minute-20260306-2244

Interpretation:

- the 30-second shared-cache TTL expired
    
- CloudFront fetched a fresh response from origin
    
- origin-driven caching is working correctly
    

---

### 2) Prove `private, no-store` never caches

curl -i https://keyesopendoors.com/api/list | sed -n '1,30p'  
curl -i https://keyesopendoors.com/api/list | sed -n '1,30p'

Observed first request:

- `HTTP/1.1 200 OK`
    
- `Cache-Control: private, no-store`
    
- `X-Cache: Miss from cloudfront`
    

Observed second request:

- `HTTP/1.1 200 OK`
    
- `Cache-Control: private, no-store`
    
- `X-Cache: Miss from cloudfront`
    

Body:

id      note    created_at  
1       lab2b-test      2026-03-06 14:53:29

Interpretation:

- CloudFront did not cache `/api/list`
    
- no cache hit behavior appeared
    
- no `Age` growth appeared
    
- safe no-store behavior is working
    

---

## Honors Write-Up

### Why origin-driven caching is safer for APIs

Origin-driven caching is safer for APIs because the application decides whether a specific response is public and cacheable. This reduces the risk of accidentally caching user-specific or sensitive API data at the CDN layer. It also makes the caching decision explicit in the origin response, which is easier to reason about and validate during testing.

### When I would still disable caching entirely

I would still disable caching entirely for endpoints that contain user-specific, session-specific, rapidly changing, or sensitive data. Examples include account data, user feeds, carts, write-after-read flows, authenticated results, and anything where stale data or cross-user response reuse would create correctness or security problems.

---

## Honors Incident Lessons

### Failure Injection: Origin forgot Cache-Control

If `/api/public-feed` stops sending `Cache-Control`, then CloudFront should stop caching it when using the managed origin-driven policy.

Expected symptoms:

- no `Hit from cloudfront`
    
- more origin traffic
    
- lower cache effectiveness
    

Fix:

- restore the correct origin header:
    

Cache-Control: public, s-maxage=30, max-age=0

### Failure Injection: Cache fragmentation

If too many headers are forwarded into the cache key, hit ratio drops because CloudFront creates too many cache variants.

Fix:

- keep the cache key minimal
    
- only include values that truly change the response
    

---

## Honors Final Result

The honors implementation worked correctly:

- `/api/public-feed` used origin-driven caching
    
- CloudFront transitioned `Miss -> Hit -> Miss` based on the 30-second TTL
    
- `/api/list` returned `Cache-Control: private, no-store`
    
- `/api/list` never showed cache-hit behavior
    
- the honors design safely separated public cacheable API data from private non-cacheable API data
