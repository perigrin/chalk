my %h; my $k = "a"; $h{$k} = ($k = "b"); print join(",", map {"$_=$h{$_}"} sort keys %h), "\n";
