my @a = (1,2,3,4); my %d = delete %a[0,3]; print join(",", map {"$_$d{$_}"} sort keys %d), "|", scalar(@a), "\n";
