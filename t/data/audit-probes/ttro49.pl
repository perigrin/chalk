package V; use overload '<=>' => sub { 0 }, '""' => sub { "S" }; sub new { bless {}, shift } package main; my $o = V->new; print $o == 5 ? "eq" : "ne", $o < 5 ? "lt" : "ge", "\n";
