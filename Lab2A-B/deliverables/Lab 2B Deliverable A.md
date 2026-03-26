
### 1) Two Cache Policies

#### Static cache policy
Resource:
- `aws_cloudfront_cache_policy.lochearn_cache_static01`

Purpose:
- aggressive caching for `/static/*`

Configuration summary:
- long TTLs
- cookies: none
- headers: none
- query strings: none

Why:
- static files are the same for all users, so CloudFront should cache them aggressively and avoid cache fragmentation

#### API cache policy
Resource:
- `aws_cloudfront_cache_policy.lochearn_cache_api_disabled01`

Purpose:
- disable caching for `/api/*` by default

Configuration summary:
- `default_ttl = 0`
- `max_ttl = 0`
- `min_ttl = 0`
- cookies: none
- headers: none
- query strings: none

Why:
- API responses may be dynamic or user-specific, so the safest default is to disable caching

---

### 2) Two Origin Request Policies

#### Static origin request policy
Resource:
- `aws_cloudfront_origin_request_policy.lochearn_orp_static01`

Purpose:
- minimal forwarding for `/static/*`

Configuration summary:
- cookies: none
- headers: none
- query strings: none

Why:
- static content does not need extra viewer request data forwarded to the origin

#### API origin request policy
Resource:
- `data.aws_cloudfront_origin_request_policy.lochearn_orp_all_viewer01`

Purpose:
- forward viewer request details for `/api/*`

Configuration summary:
- uses AWS managed `Managed-AllViewer`

Why:
- the API may need request context such as headers, cookies, or query strings, but those values should not be used as the cache key when caching is disabled

---

### 3) Two Cache Behaviors

#### Static behavior
Path pattern:
- `/static/*`

Attached policies:
- `aws_cloudfront_cache_policy.lochearn_cache_static01`
- `aws_cloudfront_origin_request_policy.lochearn_orp_static01`
- `aws_cloudfront_response_headers_policy.lochearn_rsp_static01`

Purpose:
- aggressively cache static content and add explicit `Cache-Control` headers

#### API behavior
Path pattern:
- `/api/*`

Attached policies:
- `aws_cloudfront_cache_policy.lochearn_cache_api_disabled01`
- `data.aws_cloudfront_origin_request_policy.lochearn_orp_all_viewer01`

Purpose:
- disable caching for normal API responses while still forwarding request details to the origin

---

### Honors Behavior Used
Additional behavior:
- `/api/public-feed`

Attached policies:
- `data.aws_cloudfront_cache_policy.lochearn_use_origin_cache_headers01`
- `data.aws_cloudfront_origin_request_policy.lochearn_orp_all_viewer_except_host01`

Purpose:
- allow origin-driven caching only when the origin explicitly sends cacheable headers such as `Cache-Control: public, max-age=60`