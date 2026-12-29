# a builtin that writes makes the element first
use v5.44;
no warnings 'uninitialized';
my %h;
$h{n} =~ s/x/y/;
for my $v ( values %h ) {
    #~ $v  Str | Undef
}
