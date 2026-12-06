package V; use overload '""' => sub { $_[0]{n} }; sub new { bless {n => $_[1]}, $_[0] } package main; my @o = map { V->new($_) } qw(b a c); print join(",", sort { "$a" cmp "$b" } @o), "\n";
