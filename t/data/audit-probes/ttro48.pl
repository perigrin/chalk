package V; use overload 'bool' => sub { 1 }, '""' => sub { "S" }, '0+' => sub { 7 }; sub new { bless {}, shift } package main; my $o = V->new; print $o + 1, "$o", $o ? "t" : "f", "\n";
