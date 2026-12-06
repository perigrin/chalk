package V; use overload 'bool' => sub { 0 }; sub new { bless {}, shift } package main; my $o = V->new; print $o ? "t" : "f", defined($o) ? "d" : "u", ref($o), "\n";
