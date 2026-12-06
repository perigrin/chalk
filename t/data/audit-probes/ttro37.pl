package V; use overload '""' => sub { "S" }; sub new { bless {}, shift } package main; my $o = V->new; print "a${o}b", " @{[ $o ]} ", "pre" . $o . "post", "\n";
