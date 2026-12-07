my $r = [$ENV{CHALK_NO_SUCH} // ()]; print @$r ? "full\n" : "empty\n"; push @$r, 1; print @{$r} ? "full\n" : "empty\n";
