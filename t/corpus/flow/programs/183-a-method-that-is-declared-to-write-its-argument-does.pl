# a method that is declared to write its argument does
use v5.44;
open my $in, '<', \'hello';
my $buffer = 1;
$in->read($buffer, 5);
#: $buffer  Str
