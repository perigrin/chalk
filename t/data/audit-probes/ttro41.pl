package V; use overload '""' => sub { $_[0]{c}++; "S" }; sub new { bless {c => 0}, shift } package main; my $o = V->new; my $s = "$o$o"; $s .= $o; print $o->{c}, "\n";
