my %h; sub f { 1 } f($h{x}{y}); print exists $h{x} ? 1 : 0, "\n";
