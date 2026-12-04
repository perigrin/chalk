my %h; my $k = "a"; $h{$k .= "x"} = $k; print join(",", map {"$_=$h{$_}"} sort keys %h), "\n";
