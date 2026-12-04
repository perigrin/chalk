our %h = (a=>1,b=>2,c=>3); { delete local @h{qw(a b)}; print join(",", sort keys %h), ";"; } print join(",", sort keys %h), "\n";
