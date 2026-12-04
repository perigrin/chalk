my $data = "a,b\n\nc,d\n"; open(my $fh, "<", \$data) or die; local $/ = ""; my @paras = <$fh>; print scalar(@paras), "\n";
