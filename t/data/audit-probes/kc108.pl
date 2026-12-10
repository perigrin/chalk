my @w; sub ctx { push @w, wantarray ? 'L' : defined(wantarray) ? 'S' : 'V'; 1 } ctx(); if (ctx()) { } for (ctx()) { } my $t = ctx() ? 1 : 0; print "@w\n";
