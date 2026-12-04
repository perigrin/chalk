use v5.38; my $n = 0; { package P; sub new { $n++; bless {}, shift } } P->new for 1..3; say $n;
