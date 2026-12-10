my %h = (k => 'ab'); sub g { (local $_ = $h{k}) =~ s/a/A/; print "$_ $h{k}\n" } g();
