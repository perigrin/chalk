my $v = eval { open my $fh, '<', "/nonexistent/x" or die "GAP: no file\n"; 1 }; print defined $v ? "v\n" : "died $@";
