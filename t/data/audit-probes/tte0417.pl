my $r = [1, 2]; my $keep = $r; sub c { $r = [7, 8]; "c" } print sprintf("%s|%s", $r->@*, c()), "\n";
