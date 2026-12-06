package V; use overload '""' => sub { "str" }; sub new { bless {}, shift } package main; my $o = V->new; print "$o", " ", $o . "!", " ", length($o), "\n";
