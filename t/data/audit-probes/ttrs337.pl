use strict; my $n = [1]; my $v = eval { die %$n; 1 }; print $@ =~ /Not a HASH/ ? "kind" : "other", "\n";
