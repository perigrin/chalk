my @w = ("a", "b"); sub inc { $_ .= "!" for @_ } inc(map { s/z/y/r } @w); print "@w\n";
