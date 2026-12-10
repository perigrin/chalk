my %h = (a => 'ab'); for my $e (values %h) { undef $e; print "[", $e // 'u', "]" } print "[", $h{a} // 'u', "]\n";
