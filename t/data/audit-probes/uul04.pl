package K; my $live = 0; sub new { $live++; bless {}, shift } sub DESTROY { $live-- } package main; { my @o = map { K->new } 1..3; print $live; } print "$live\n";
