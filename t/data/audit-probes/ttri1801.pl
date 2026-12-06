use strict; my %h; { local @h{"a", "b"} } print scalar(keys %h), "\n";
