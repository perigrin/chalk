use strict; my %h; sub f { } f(@h{"a", "b"}); print scalar(keys %h), "\n";
