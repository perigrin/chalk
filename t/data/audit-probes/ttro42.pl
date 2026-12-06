package V; use overload '==' => sub { $_[0]{c}++; 1 }; sub new { bless {c => 0}, shift } package main; my $o = V->new; my $r = $o == 1; $r = 1 == $o; print $o->{c}, "\n";
