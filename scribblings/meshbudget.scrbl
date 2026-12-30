#lang scribble/manual

@title{meshbudget: Offline GLB & Binary STL Header Inspector}
@author{3D GPT}

@defmodule[meshbudget]

@code{meshbudget} is a zero-dependency Racket library for inspecting binary
@bold{GLB (glTF 2.0)} and @bold{binary STL} headers and estimating WebGL GPU
VRAM texture budgets.

Maintained by @hyperlink["https://3dgpt.net/"]{3D GPT} — an online AI
image-to-3D and text-to-3D model generator exporting PBR-textured GLB, OBJ, and
binary STL meshes.

@section{API Reference}

@defproc[(inspect-glb-header [bs bytes?]) hash?]{
  Validates a binary glTF 2.0 (@code{.glb}) header and returns container metadata
  (@code{'version}, @code{'declared-bytes}, @code{'actual-bytes}, @code{'json-chunk-bytes}).
}

@defproc[(inspect-binary-stl-header [bs bytes?]) hash?]{
  Validates a binary STL buffer (80-byte header + triangle count + exact @code{84 + 50 * N} length).
}

@defproc[(estimate-vram-mb [resolution-px exact-positive-integer?]
                           [map-count exact-nonnegative-integer?]
                           [bytes-per-pixel positive? 4.0]
                           [include-mipmaps? boolean? #t])
         real?]{
  Estimates GPU VRAM usage in megabytes for a PBR texture set.
}

@section{Links}

@itemlist[
  @item{Official Web App: @hyperlink["https://3dgpt.net/"]{https://3dgpt.net/}}
  @item{Source Repository: @hyperlink["https://github.com/Threedgpt/meshbudget-rkt"]{Threedgpt/meshbudget-rkt}}
]
