# too few arguments
use v5.44;
sub area ($w, $h) { return $w * $h }
area(3);    # certain: Too few arguments for subroutine
