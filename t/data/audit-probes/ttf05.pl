my $x = "a"; sub c { $x = 9; "c" } my %h = (k => $x =~ s/a/b/r, j => c()); print "$h{k}$h{j}\n";
