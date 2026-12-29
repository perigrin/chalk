# an element refaliased to another
use v5.44;
use experimental 'refaliasing';
my %h = ( a => 1, b => 2 );
\$h{a} = \$h{b};
$h{a} = [];
#~ $h{b}  ArrayRef | Int | Undef
