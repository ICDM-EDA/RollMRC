# Third-Party Components

This binary distribution includes unmodified third-party libraries (dynamically
bundled in `cli/linux/lib/` or statically linked into the Windows CLI and native
KLayout installers). Each component remains under its own upstream license.

| Component | Location / Usage | License | Upstream |
| --- | --- | --- | --- |
| OpenCV 4.14 | `cli/linux/lib/libopencv_*.so.414` | Apache License 2.0 | https://github.com/opencv/opencv |
| Boost.Geometry | Header-only (compiled into CLI & KLayout engine) | Boost Software License 1.0 | https://www.boost.org |
| zlib | `cli/linux/lib/libz.so.1` & native installers | zlib License | https://zlib.net |
| libjpeg-turbo | `cli/linux/lib/libjpeg.so.62` | IJG / BSD-3-Clause | https://github.com/libjpeg-turbo/libjpeg-turbo |
| libpng | `cli/linux/lib/libpng16.so.16` | libpng License | http://www.libpng.org/pub/png/libpng.html |
| libtiff | `cli/linux/lib/libtiff.so.5` | libtiff License (BSD-like) | https://libtiff.gitlab.io/libtiff/ |
| JBIG-KIT | `cli/linux/lib/libjbig.so.2.1` | GPL-2.0 | https://www.cl.uni-hamburg.de/~mgk25/jbigkit/ |
| libwebp | `cli/linux/lib/libwebp*.so.*` | BSD-3-Clause | https://chromium.googlesource.com/webm/libwebp |
| GCC Runtime | `cli/linux/lib/libstdc++.so.6`, `libgcc_s.so.1`, `libgomp.so.1`, static MinGW runtime | GPL-3.0 with GCC Runtime Library Exception | https://gcc.gnu.org |

Source code and full license texts for every third-party component are available
from the upstream links listed above.
