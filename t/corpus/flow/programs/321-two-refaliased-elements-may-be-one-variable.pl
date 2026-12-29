# two refaliased elements may be one variable
use v5.44;
use feature 'refaliasing';
no warnings 'experimental::refaliasing';
my ( @a, %h, $x, $y );
\$a[0] = \$x;
\$a[1] = \$x;
$a[0] = 1;
$a[1] = [];
#~ $a[0]  Int | ArrayRef | Undef
\$h{a} = \$y;
\$h{b} = \$y;
$h{a} = 1;
$h{b} = [];
#~ $h{a}  Int | ArrayRef
