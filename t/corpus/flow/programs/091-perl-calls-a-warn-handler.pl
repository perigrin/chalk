# perl calls a warn handler
use v5.44;
my $x = 1;
$SIG{__WARN__} = sub ($m) { $x = $m };
warn {};
#~ $x  Int | Str | HashRef
