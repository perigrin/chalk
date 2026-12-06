package V; use overload '0+' => sub { $_[0]{v} }, fallback => 1; sub new { bless {v => $_[1]}, $_[0] } package main; my $o = V->new(5); print $o + 1, $o * 2, $o == 5 ? "eq" : "ne", "\n";
