package V; use overload '""' => sub { $_[0]{n} }, fallback => 1; sub new { bless {n => $_[1]}, $_[0] } package main; my %h; my $o = V->new("key"); $h{$o} = 1; print join(",", keys %h), "\n";
