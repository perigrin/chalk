package V; use overload '""' => sub { $_[0]{n} }, fallback => 1; sub new { bless {n => $_[1]}, $_[0] } package main; my $o = V->new("x"); print $o eq "x" ? "eq" : "ne", $o . "y", "\n";
