my $r = { k => { j => 'a' } }; $$r{k}{j} .= 'z'; ${ $r->{k} }{j} .= 'y'; print "$r->{k}{j}\n";
