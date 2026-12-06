use strict; my $o = {}; if ($o->{a} && $o->{a}{b}) { } print scalar(keys %$o), "\n";
