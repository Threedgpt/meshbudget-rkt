#lang racket/base

(require racket/string)

(provide inspect-glb-header
         inspect-binary-stl-header
         estimate-vram-mb)

(define (u32-le bs offset)
  (integer-bytes->integer bs #f #f offset (+ offset 4)))

(define (inspect-glb-header bs)
  (unless (and (bytes? bs) (>= (bytes-length bs) 20))
    (error 'inspect-glb-header "buffer too small for GLB header (need >= 20 bytes)"))
  (define magic (u32-le bs 0))
  (unless (= magic #x46546C67)
    (error 'inspect-glb-header "invalid GLB magic header"))
  (define ver (u32-le bs 4))
  (unless (= ver 2)
    (error 'inspect-glb-header "unsupported GLB version: ~a" ver))
  (define declared (u32-le bs 8))
  (when (> declared (bytes-length bs))
    (error 'inspect-glb-header "truncated GLB buffer"))
  (define chunk-len (u32-le bs 12))
  (define chunk-type (u32-le bs 16))
  (unless (and (= chunk-type #x4E4F534A) (<= (+ 20 chunk-len) (bytes-length bs)))
    (error 'inspect-glb-header "missing or truncated GLB JSON chunk"))
  (hasheq 'version ver
          'declared-bytes declared
          'actual-bytes (bytes-length bs)
          'json-chunk-bytes chunk-len))

(define (inspect-binary-stl-header bs)
  (unless (and (bytes? bs) (>= (bytes-length bs) 84))
    (error 'inspect-binary-stl-header "buffer too small for binary STL (need >= 84 bytes)"))
  (define tris (u32-le bs 80))
  (define expected (+ 84 (* tris 50)))
  (unless (= (bytes-length bs) expected)
    (error 'inspect-binary-stl-header "invalid binary STL byte size: expected ~a, got ~a" expected (bytes-length bs)))
  (define hdr (string-trim (bytes->string/utf-8 (subbytes bs 0 80) #\?) (string #\nul) #:left? #f))
  (hasheq 'header-text (string-trim hdr)
          'triangles tris
          'actual-bytes (bytes-length bs)))

(define (estimate-vram-mb resolution-px map-count [bytes-per-pixel 4.0] [include-mipmaps? #t])
  (unless (and (> resolution-px 0) (>= map-count 0) (> bytes-per-pixel 0))
    (error 'estimate-vram-mb "invalid resolution, map count, or bytes-per-pixel"))
  (define mip (if include-mipmaps? (/ 4.0 3.0) 1.0))
  (define total (* resolution-px resolution-px bytes-per-pixel map-count mip))
  (/ (round (* (/ total (* 1024.0 1024.0)) 100.0)) 100.0))

(module+ test
  (require rackunit)
  (define body #"{\"asset\":{\"version\":\"2.0\"}} ")
  (define total (+ 20 (bytes-length body)))
  (define glb
    (bytes-append (integer->integer-bytes #x46546C67 4 #f #f)
                  (integer->integer-bytes 2 4 #f #f)
                  (integer->integer-bytes total 4 #f #f)
                  (integer->integer-bytes (bytes-length body) 4 #f #f)
                  (integer->integer-bytes #x4E4F534A 4 #f #f)
                  body))
  (define g (inspect-glb-header glb))
  (check-equal? (hash-ref g 'version) 2)
  (check-equal? (hash-ref g 'actual-bytes) total)

  (define stl
    (bytes-append #"3D GPT mesh"
                  (make-bytes (- 80 11) 0)
                  (integer->integer-bytes 2 4 #f #f)
                  (make-bytes 100 0)))
  (define s (inspect-binary-stl-header stl))
  (check-equal? (hash-ref s 'triangles) 2)
  (check-equal? (hash-ref s 'header-text) "3D GPT mesh")
  (check-exn exn:fail? (lambda () (inspect-binary-stl-header (subbytes stl 0 100))))

  (check-equal? (estimate-vram-mb 2048 3 4.0 #t) 64.0))
