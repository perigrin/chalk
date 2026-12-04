package D; my @log; sub new { my $c = shift; push @log, "new"; bless {}, $c } sub DESTROY { push @log, "destroy" } sub log { "@log" } package main; { my $o = D->new; } D->new; print D->log, "\n";
