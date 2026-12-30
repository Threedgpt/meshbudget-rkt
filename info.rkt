#lang info
(define collection "meshbudget")
(define deps '("base"))
(define build-deps '("scribble-lib" "racket-doc" "rackunit-lib"))
(define scribblings '(("scribblings/meshbudget.scrbl" ())))
(define pkg-desc "Offline binary GLB (glTF 2.0) and binary STL header inspector + WebGL GPU VRAM estimator — by 3D GPT")
(define version "0.1.0")
(define pkg-authors '("3D GPT <support@3dgpt.net>"))
(define license 'MIT)
