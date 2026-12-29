# an index from the end names another element after a push
use v5.44;
my @a = (1, []);
if (!ref $a[-2]) {
    #~ $a[-2]  Int | Undef
    push @a, 3;
    #~ $a[-2]  Int | ArrayRef | Undef
}
