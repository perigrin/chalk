# what a variable led to is still written after it was handed out
use v5.44;
package K { sub touch { $_[1]{seen}++; return } }
my $h = { n => 1 };
my $r = $h;
K->touch($h);
#: $h  HashRef
$h->{n} = [];
my $got = $r->{n};
#: $got  ArrayRef
