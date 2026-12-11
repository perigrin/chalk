my %h = (a => 1); print scalar(%h) ? 1 : 0; undef %h; print scalar(%h) ? 1 : 0, "\n";
