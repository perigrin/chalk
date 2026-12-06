use strict; my $u; sub f { } f(@$u); print ref($u) || "undef", "\n";
