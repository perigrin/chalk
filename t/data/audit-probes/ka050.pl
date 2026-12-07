my $h = {}; print %$h ? "y" : "n"; $h->{a} = 0; print %{$h} ? "y" : "n", "\n";
