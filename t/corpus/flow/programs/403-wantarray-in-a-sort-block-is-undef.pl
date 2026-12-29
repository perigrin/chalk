# wantarray in a sort block is undef
use v5.44;
use List::Util 'first';
my $in_sub;
sub by { $in_sub = wantarray // []; return $a <=> $b }
sub f { my $w = 0; my @s = sort { $w = wantarray ? 1 : []; $a <=> $b } 2, 1; return $w }
my ($got) = f();
#~ $got  ArrayRef | Int
sub g { my $w; my @s = sort { $w = wantarray; $a <=> $b } 2, 1; return $w }
my ($undef) = g();
#: $undef  Undef
sub h { my @s = sort by 2, 1; return 1 }
my ($one) = h();
#~ $in_sub  False | Undef
sub i { my $w = 0; my $x = first { $w = wantarray // []; 1 } 1; return $w }
my ($first) = i();
#~ $first  False | Int
sub j { my $w = 0; my @m = map { $w = wantarray ? [] : 1 } 1; return $w }
my ($map) = j();
#~ $map  ArrayRef | Int
sub k { my $w = 0; 'x' =~ /x(?{ $w = wantarray })/; return $w }
my ($code) = k();
#~ $code  False | Int
sub l { my $w = 0; my $s = 'x'; $s =~ s/x/$w = wantarray ? [] : 1/e; return $w }
my ($replaced) = l();
#~ $replaced  ArrayRef | Int
