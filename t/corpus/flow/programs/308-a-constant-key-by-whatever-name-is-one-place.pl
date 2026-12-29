# a constant key by whatever name is one place
use v5.44;
use constant NAME => 'a';
my %h = ( a => 1, b => [] );
my $look = sub {
    #~ $h{b}  ArrayRef | Undef
    #~ $h{a}  Int | Str | Undef
    return;
};
$h{ +NAME } = 'abc';
$h{ 'c' . 'd' } = {};
$look->();
