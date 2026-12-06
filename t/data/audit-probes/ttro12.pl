package V; use overload 'bool' => sub { 0 }; sub new { bless {}, shift } package main; my $o = V->new; if ($o) { print "t\n" } else { print "f\n" } print "u\n" unless $o; while ($o) { last }
