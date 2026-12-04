my $ok = eval { die "x\n"; 1 }; print $ok ? "t" : "f", "\n"; my $w = ""; local $SIG{__WARN__} = sub { $w .= "w:$_[0]" }; warn "careful\n"; print $w;
