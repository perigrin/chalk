my %g; push @{$g{join "", sort split //, $_}}, $_ for qw(listen silent enlist google gogole cat act); print join(" | ", map { join(",", sort @{$g{$_}}) } sort keys %g), "\n";
