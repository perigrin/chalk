package Err { sub new { my ($c, %a) = @_; bless {%a}, $c } sub msg { $_[0]{msg} } } package main; eval { die Err->new(msg => "boom") }; print ref($@), " ", $@->msg, "\n";
