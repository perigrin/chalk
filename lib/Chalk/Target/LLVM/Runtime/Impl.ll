; chalk runtime: Chalk::Impl::ENV
@si_Chalk_Impl_ENV_1 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::ENV::FETCH\00"
@si_Chalk_Impl_ENV_2 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::ENV\00"
@si_Chalk_Impl_ENV_3 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::ENV\22 constructor: \00"
@si_Chalk_Impl_ENV_3.box = private constant %Str { i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_ENV_3, i64 0, i64 0), i64 60, i8 0 }
@si_Chalk_Impl_ENV_4 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_ENV_4.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_4, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_ENV_5 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_ENV_5.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_ENV_5, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_ENV_6 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_ENV_6.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_ENV_6, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_ENV_7 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_ENV_7.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_7, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_ENV_8 = private unnamed_addr constant [35 x i8] c" at Chalk::Impl::ENV::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_ENV_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  %v6.s0 = call %Str @t2_slot_str(%Slot %v4)
  %v6.a0 = call i8* @t2_cstr(%Str %v6.s0)
  %v6.r = call i8* @getenv(i8* %v6.a0)
  %v6 = call %Slot @t2_box_cstr(i8* %v6.r)
  call void @t2_free(i8* %v6.a0)
  call void @t2_drop_read(%Str %v6.s0, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v8 = load i1, i1* @t2_dying
  br i1 %v8, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v6)
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v10)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v10
cont2:
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_ENV_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_ENV_1, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_ENV_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_ENV___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  call void @t2_drop_array(%Array* %v3)
  %v6 = call %Slot @t2_aref(%Array* %v2)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop_array(%Array* %v2)
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  %v10 = select i1 %v0, %Slot %v6, %Slot %v9
  call void @t2_dup(%Slot %v10)
  call void @t2_drop(%Slot %v6)
  ret %Slot %v10
}

define internal %Slot @fi_Chalk_Impl_ENV___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_ENV___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_ENV_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_ENV_2, i64 0, i64 0), i64 16)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v40 = add i1 0, 0
  %v41 = add i1 0, 1
  store i1 %v40, i1* @t2_want
  store i1 %v41, i1* @t2_void
  %v43 = call %Slot @fi_Chalk_Impl_ENV___INITFIELDS()
  call void @t2_drop(%Slot %v43)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_ENV_3, i64 0, i64 0), i64 60)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_4, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_4.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_3.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_ENV_5, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_5.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_ENV_6, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_6.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v74)
  call void @t2_drop(%Slot %v70)
  %v77 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v77)
  %v79 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v77)
  call void @t2_drop(%Slot %v75)
  call void @t2_drop(%Slot %v77)
  %v82 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_7, i64 0, i64 0), i64 2)
  %v83 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_7.box to i64))
  %v84 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v83)
  call void @t2_drop(%Slot %v79)
  %v86 = call %Str @t2_slot_ustr_own(%Slot %v84)
  call void @t2_drop(%Slot %v84)
  %v88 = call %Str @t2_str(i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_Impl_ENV_8, i64 0, i64 0), i64 34)
  %v89 = call %Str @t2_die_msg(%Str %v86, %Str %v88)
  call void @t2_drop_str(%Str %v86)
  call void @t2_die_unwind(%Str %v89)
  %v92 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v92)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v92
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v98 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v98)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v98
}

define internal %Slot @fi_Chalk_Impl_ENV_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_ENV_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::Hash
@si_Chalk_Impl_Hash_1 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::%pair\00"
@si_Chalk_Impl_Hash_2 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::Hash::@pending\00"
@si_Chalk_Impl_Hash_3 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::Hash::DELETE\00"
@si_Chalk_Impl_Hash_4 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::Hash::EXISTS\00"
@si_Chalk_Impl_Hash_5 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::FETCH\00"
@si_Chalk_Impl_Hash_6 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::Hash::NEXTKEY\00"
@si_Chalk_Impl_Hash_7 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::STORE\00"
@si_Chalk_Impl_Hash_8 = private unnamed_addr constant [18 x i8] c"Chalk::Impl::Hash\00"
@si_Chalk_Impl_Hash_9 = private unnamed_addr constant [62 x i8] c"Unrecognized parameters for \22Chalk::Impl::Hash\22 constructor: \00"
@si_Chalk_Impl_Hash_9.box = private constant %Str { i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_Impl_Hash_9, i64 0, i64 0), i64 61, i8 0 }
@si_Chalk_Impl_Hash_10 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_Hash_10.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_10, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Hash_11 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_Hash_11.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Hash_11, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_Hash_12 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_Hash_12.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Hash_12, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_Hash_13 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_Hash_13.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_13, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Hash_14 = private unnamed_addr constant [36 x i8] c" at Chalk::Impl::Hash::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_Hash_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  call void @t2_hassign(%Slot %v4, %Array* %v2)
  call void @t2_drop(%Slot %v4)
  call void @t2_drop_array(%Array* %v2)
  %v9 = call %Array* @t2_new_array()
  %v10 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  %v11 = call %Slot @t2_hget(%Slot %a0, %Str %v10)
  call void @t2_dup(%Slot %v11)
  %v13 = call %Array* @t2_aderef(%Slot %v11)
  call void @t2_dup_array(%Array* %v13)
  call void @t2_drop(%Slot %v11)
  call void @t2_aassign(%Array* %v13, %Array* %v9)
  call void @t2_drop_array(%Array* %v13)
  call void @t2_drop_array(%Array* %v9)
  %v19 = call %Array* @t2_new_array()
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v19, %Array* %v20)
  call void @t2_drop_array(%Array* %v20)
  %v23 = call %Slot @t2_aref(%Array* %v19)
  call void @t2_dup(%Slot %v23)
  call void @t2_drop_array(%Array* %v19)
  %v26 = call %Slot @t2_slot(i8 0, i64 0)
  %v27 = select i1 %v0, %Slot %v23, %Slot %v26
  call void @t2_dup(%Slot %v27)
  call void @t2_drop(%Slot %v23)
  ret %Slot %v27
}

define internal %Slot @fi_Chalk_Impl_Hash_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_Hash_CLEAR(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Hash_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Str @t2_slot_key(%Slot %a1)
  %v6 = call %Slot @t2_hdelete(%Slot %v3, %Str %v5)
  call void @t2_drop(%Slot %v3)
  call void @t2_drop_str(%Str %v5)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_Hash_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Hash_DELETE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Str @t2_slot_key(%Slot %a1)
  %v6 = call i1 @t2_hexists(%Slot %v3, %Str %v5)
  call void @t2_drop(%Slot %v3)
  call void @t2_drop_str(%Str %v5)
  %v9 = call %Slot @t2_box_bool(i1 %v6)
  ret %Slot %v9
}

define internal %Slot @fi_Chalk_Impl_Hash_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_Hash_4, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Hash_EXISTS(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Str @t2_slot_key(%Slot %a1)
  %v6 = call %Slot @t2_hget(%Slot %v3, %Str %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v3)
  call void @t2_drop_str(%Str %v5)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_Hash_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_5, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Hash_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = call %Array* @t2_hkeys(%Slot %v4)
  call void @t2_drop(%Slot %v4)
  call void @t2_aappend(%Array* %v2, %Array* %v6)
  call void @t2_drop_array(%Array* %v6)
  %v10 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  %v11 = call %Slot @t2_hget(%Slot %a0, %Str %v10)
  call void @t2_dup(%Slot %v11)
  %v13 = call %Array* @t2_aderef(%Slot %v11)
  call void @t2_dup_array(%Array* %v13)
  call void @t2_drop(%Slot %v11)
  call void @t2_aassign(%Array* %v13, %Array* %v2)
  call void @t2_drop_array(%Array* %v2)
  %v18 = call %Slot @t2_ashift(%Array* %v13)
  call void @t2_drop_array(%Array* %v13)
  ret %Slot %v18
}

define internal %Slot @fi_Chalk_Impl_Hash_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_Hash_FIRSTKEY(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Array* @t2_aderef(%Slot %v3)
  call void @t2_dup_array(%Array* %v5)
  call void @t2_drop(%Slot %v3)
  %v8 = call %Slot @t2_ashift(%Array* %v5)
  call void @t2_drop_array(%Array* %v5)
  ret %Slot %v8
}

define internal %Slot @fi_Chalk_Impl_Hash_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_Hash_6, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Hash_NEXTKEY(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_slot_key(%Slot %a1)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  call void @t2_hset(%Slot %v4, %Str %v2, %Slot %a2)
  call void @t2_drop(%Slot %v4)
  call void @t2_drop_str(%Str %v2)
  %v9 = call %Array* @t2_new_array()
  %v10 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v9, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v13 = call %Slot @t2_aref(%Array* %v9)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop_array(%Array* %v9)
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  %v17 = select i1 %v0, %Slot %v13, %Slot %v16
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v13)
  ret %Slot %v17
}

define internal %Slot @fi_Chalk_Impl_Hash_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_7, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_Impl_Hash_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Hash___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v8 = add i64 0, 0
  %v9 = call %Slot @t2_aget(%Array* %v3, i64 %v8)
  call void @t2_dup(%Slot %v9)
  call void @t2_cell_set(%Slot* %v0, %Slot %v9)
  %v12 = add i64 0, 1
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v16 = add i64 0, 2
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v17)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  call void @t2_dup(%Slot %v21)
  call void @t2_drop_array(%Array* %v3)
  call void @t2_drop(%Slot %v21)
  %v25 = call %Slot @t2_hnew()
  %v26 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v9, %Str %v26, %Slot %v25)
  call void @t2_drop(%Slot %v25)
  %v29 = call %Array* @t2_new_array()
  %v30 = call %Slot @t2_aref(%Array* %v29)
  call void @t2_dup(%Slot %v30)
  call void @t2_drop_array(%Array* %v29)
  %v33 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v9, %Str %v33, %Slot %v30)
  call void @t2_drop(%Slot %v9)
  call void @t2_drop(%Slot %v30)
  %v37 = call %Array* @t2_new_array()
  %v38 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v37, %Array* %v38)
  call void @t2_drop_array(%Array* %v38)
  %v41 = call %Slot @t2_aref(%Array* %v37)
  call void @t2_dup(%Slot %v41)
  call void @t2_drop_array(%Array* %v37)
  %v44 = call %Slot @t2_slot(i8 0, i64 0)
  %v45 = select i1 %v1, %Slot %v41, %Slot %v44
  call void @t2_dup(%Slot %v45)
  call void @t2_drop(%Slot %v41)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v45
}

define internal %Slot @fi_Chalk_Impl_Hash___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  call void @t2_dup(%Slot %a3)
  %r = call %Slot @fi_Chalk_Impl_Hash___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  call void @t2_drop(%Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Hash_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_8, i64 0, i64 0), i64 17)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v23, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v31)
  %v35 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v35)
  %v37 = add i1 0, 0
  %v38 = add i1 0, 1
  store i1 %v37, i1* @t2_want
  store i1 %v38, i1* @t2_void
  %v40 = call %Slot @fi_Chalk_Impl_Hash___INITFIELDS(%Slot %v35, %Slot %v11, %Slot %v27, %Slot %v31)
  call void @t2_drop(%Slot %v35)
  call void @t2_drop(%Slot %v27)
  call void @t2_drop(%Slot %v31)
  call void @t2_drop(%Slot %v40)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_Impl_Hash_9, i64 0, i64 0), i64 61)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_10, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_10.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_9.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Hash_11, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_11.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Hash_12, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_12.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v74)
  call void @t2_drop(%Slot %v70)
  %v77 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v77)
  %v79 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v77)
  call void @t2_drop(%Slot %v75)
  call void @t2_drop(%Slot %v77)
  %v82 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_13, i64 0, i64 0), i64 2)
  %v83 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_13.box to i64))
  %v84 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v83)
  call void @t2_drop(%Slot %v79)
  %v86 = call %Str @t2_slot_ustr_own(%Slot %v84)
  call void @t2_drop(%Slot %v84)
  %v88 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_Hash_14, i64 0, i64 0), i64 35)
  %v89 = call %Str @t2_die_msg(%Str %v86, %Str %v88)
  call void @t2_drop_str(%Str %v86)
  call void @t2_die_unwind(%Str %v89)
  %v92 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v92)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v92
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v98 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v98)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v98
}

define internal %Slot @fi_Chalk_Impl_Hash_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_Hash_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::INC
@si_Chalk_Impl_INC_1 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::refuse\00"
@si_Chalk_Impl_INC_2 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_Impl_INC_2.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_INC_2, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_Impl_INC_3 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_Impl_INC_3.box = private constant %Str { i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_INC_3, i64 0, i64 0), i64 1, i8 0 }
@si_Chalk_Impl_INC_4 = private unnamed_addr constant [31 x i8] c"%INC emptied or assigned whole\00"
@si_Chalk_Impl_INC_4.box = private constant %Str { i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_INC_4, i64 0, i64 0), i64 30, i8 0 }
@si_Chalk_Impl_INC_5 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::DELETE\00"
@si_Chalk_Impl_INC_6 = private unnamed_addr constant [24 x i8] c"a delete from %INC (of \00"
@si_Chalk_Impl_INC_6.box = private constant %Str { i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_6, i64 0, i64 0), i64 23, i8 0 }
@si_Chalk_Impl_INC_7 = private unnamed_addr constant [17 x i8] c": a load undone)\00"
@si_Chalk_Impl_INC_7.box = private constant %Str { i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_7, i64 0, i64 0), i64 16, i8 0 }
@si_Chalk_Impl_INC_8 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::EXISTS\00"
@si_Chalk_Impl_INC_9 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::INC::%registry\00"
@si_Chalk_Impl_INC_10 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::$whole\00"
@si_Chalk_Impl_INC_11 = private unnamed_addr constant [9 x i8] c"whether \00"
@si_Chalk_Impl_INC_11.box = private constant %Str { i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_INC_11, i64 0, i64 0), i64 8, i8 0 }
@si_Chalk_Impl_INC_12 = private unnamed_addr constant [55 x i8] c" is in %INC (a module chalk did not see loaded may be)\00"
@si_Chalk_Impl_INC_12.box = private constant %Str { i8* getelementptr ([55 x i8], [55 x i8]* @si_Chalk_Impl_INC_12, i64 0, i64 0), i64 54, i8 0 }
@si_Chalk_Impl_INC_13 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::INC::FETCH\00"
@si_Chalk_Impl_INC_14 = private unnamed_addr constant [64 x i8] c"the keys of %INC (which modules perl loaded is not all chalk's)\00"
@si_Chalk_Impl_INC_14.box = private constant %Str { i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_14, i64 0, i64 0), i64 63, i8 0 }
@si_Chalk_Impl_INC_15 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::INC::NEXTKEY\00"
@si_Chalk_Impl_INC_16 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::INC::STORE\00"
@si_Chalk_Impl_INC_17 = private unnamed_addr constant [23 x i8] c"a store into %INC (of \00"
@si_Chalk_Impl_INC_17.box = private constant %Str { i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INC_17, i64 0, i64 0), i64 22, i8 0 }
@si_Chalk_Impl_INC_18 = private unnamed_addr constant [16 x i8] c": a load faked)\00"
@si_Chalk_Impl_INC_18.box = private constant %Str { i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_Impl_INC_18, i64 0, i64 0), i64 15, i8 0 }
@si_Chalk_Impl_INC_19 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::INC::enter\00"
@si_Chalk_Impl_INC_20 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::INC\00"
@si_Chalk_Impl_INC_21 = private unnamed_addr constant [6 x i8] c"whole\00"
@si_Chalk_Impl_INC_22 = private unnamed_addr constant [77 x i8] c"Required parameter 'whole' is missing for \22Chalk::Impl::INC\22 constructor at \00"
@si_Chalk_Impl_INC_22.box = private constant %Str { i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_Impl_INC_22, i64 0, i64 0), i64 76, i8 0 }
@si_Chalk_Impl_INC_23 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_INC_23.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_23, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_INC_24 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_INC_24.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_24, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INC_25 = private unnamed_addr constant [44 x i8] c" at Chalk::Impl::INC::__INITFIELDS line 3.\0A\00"
@si_Chalk_Impl_INC_26 = private unnamed_addr constant [7 x i8] c"loaded\00"
@si_Chalk_Impl_INC_27 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::INC::$loaded\00"
@si_Chalk_Impl_INC_28 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::INC\22 constructor: \00"
@si_Chalk_Impl_INC_28.box = private constant %Str { i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_INC_28, i64 0, i64 0), i64 60, i8 0 }
@si_Chalk_Impl_INC_29 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_INC_29.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_29, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INC_30 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_INC_30.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INC_30, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_INC_31 = private unnamed_addr constant [35 x i8] c" at Chalk::Impl::INC::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_INC_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_INC_4, i64 0, i64 0), i64 30)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_4.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_INC_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC_CLEAR(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_6, i64 0, i64 0), i64 23)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_6.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a1)
  %v5 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_7, i64 0, i64 0), i64 16)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_7.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v9)
  %v13 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v13)
  ret %Slot %v13
cont2:
  ret %Slot %v9
}

define internal %Slot @fi_Chalk_Impl_INC_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_5, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_DELETE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_9, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Str @t2_slot_key(%Slot %a1)
  %v6 = call i1 @t2_hexists(%Slot %v3, %Str %v5)
  call void @t2_drop(%Slot %v3)
  call void @t2_drop_str(%Str %v5)
  br i1 %v6, label %then1, label %else2
then1:
  %v9 = add i1 0, 1
  %v10 = call %Slot @t2_box_bool(i1 %v9)
  %v11 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v11, %Slot %v10)
  %v13 = call %Slot @t2_aref(%Array* %v11)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop_array(%Array* %v11)
  %v16 = select i1 %v0, %Slot %v13, %Slot %v10
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v13)
  call void @t2_drop(%Slot %v10)
  br label %join8
else2:
  %v20 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_10, i64 0, i64 0), i64 24)
  %v21 = call %Slot @t2_hget(%Slot %a0, %Str %v20)
  call void @t2_dup(%Slot %v21)
  %v23 = call i1 @t2_truth_slot(%Slot %v21)
  call void @t2_drop(%Slot %v21)
  br i1 %v23, label %then3, label %else4
then3:
  %v25 = add i1 0, 0
  %v26 = call %Slot @t2_box_bool(i1 %v25)
  %v27 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v27, %Slot %v26)
  %v29 = call %Slot @t2_aref(%Array* %v27)
  call void @t2_dup(%Slot %v29)
  call void @t2_drop_array(%Array* %v27)
  %v32 = select i1 %v0, %Slot %v29, %Slot %v26
  call void @t2_dup(%Slot %v32)
  call void @t2_drop(%Slot %v29)
  call void @t2_drop(%Slot %v26)
  br label %join7
else4:
  %v36 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_INC_11, i64 0, i64 0), i64 8)
  %v37 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_11.box to i64))
  %v38 = call %Slot @t2_concat_s(%Slot %v37, %Slot %a1)
  %v39 = call %Str @t2_str(i8* getelementptr ([55 x i8], [55 x i8]* @si_Chalk_Impl_INC_12, i64 0, i64 0), i64 54)
  %v40 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_12.box to i64))
  %v41 = call %Slot @t2_concat_s(%Slot %v38, %Slot %v40)
  call void @t2_drop(%Slot %v38)
  %v43 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v41)
  call void @t2_drop(%Slot %v41)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind5, label %cont6
unwind5:
  call void @t2_drop(%Slot %v43)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  ret %Slot %v47
cont6:
  %v49 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v49, %Slot %v43)
  %v51 = call %Slot @t2_aref(%Array* %v49)
  call void @t2_dup(%Slot %v51)
  call void @t2_drop_array(%Array* %v49)
  %v54 = select i1 %v0, %Slot %v51, %Slot %v43
  call void @t2_dup(%Slot %v54)
  call void @t2_drop(%Slot %v51)
  call void @t2_drop(%Slot %v43)
  br label %join7
join7:
  %v58 = phi %Slot [ %v32, %then3 ], [ %v54, %cont6 ]
  br label %join8
join8:
  %v59 = phi %Slot [ %v16, %then1 ], [ %v58, %join7 ]
  ret %Slot %v59
}

define internal %Slot @fi_Chalk_Impl_INC_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_8, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INC_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  %v6 = add i1 0, 0
  %v7 = add i1 0, 0
  store i1 %v6, i1* @t2_want
  store i1 %v7, i1* @t2_void
  %v9 = call %Slot @fi_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v9)
  %v13 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v13)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v13
cont2:
  %v16 = call i1 @t2_truth_slot(%Slot %v9)
  call void @t2_drop(%Slot %v9)
  br i1 %v16, label %then3, label %else4
then3:
  %v18 = add i64 0, 1
  %v19 = call %Slot @t2_box_i64(i64 %v18)
  br label %join5
else4:
  %v20 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join5
join5:
  %v21 = phi %Slot [ %v19, %then3 ], [ %v20, %else4 ]
  call void @t2_dup(%Slot %v21)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v21
}

define internal %Slot @fi_Chalk_Impl_INC_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_13, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_14, i64 0, i64 0), i64 63)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_14.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_INC_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC_FIRSTKEY(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_14, i64 0, i64 0), i64 63)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_14.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_INC_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_15, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_NEXTKEY(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INC_17, i64 0, i64 0), i64 22)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_17.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a1)
  %v5 = call %Str @t2_str(i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_Impl_INC_18, i64 0, i64 0), i64 15)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_18.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v9)
  %v13 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v13)
  ret %Slot %v13
cont2:
  ret %Slot %v9
}

define internal %Slot @fi_Chalk_Impl_INC_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_16, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_Impl_INC_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Slot @t2_aref(%Array* %v2)
  call void @t2_dup(%Slot %v3)
  call void @t2_drop_array(%Array* %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC___DEFAULT_1(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_2(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_27, i64 0, i64 0), i64 25)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Array* @t2_aderef(%Slot %v3)
  call void @t2_dup_array(%Array* %v5)
  call void @t2_drop(%Slot %v3)
  %v8 = call %Array* @t2_new_array()
  %v9 = add i64 0, 0
  br label %loop1
loop1:
  %v10 = phi %Array* [ %v8, %entry0 ], [ %v10, %body2 ]
  %v11 = phi i64 [ %v9, %entry0 ], [ %v23, %body2 ]
  %v12 = call i64 @t2_alen(%Array* %v5)
  %v13 = icmp sgt i64 %v12, %v11
  br i1 %v13, label %body2, label %exit3
body2:
  %v14 = call %Slot @t2_aget(%Array* %v5, i64 %v11)
  call void @t2_dup(%Slot %v14)
  call void @t2_apush(%Array* %v10, %Slot %v14)
  call void @t2_drop(%Slot %v14)
  %v18 = add i1 0, 1
  %v19 = call %Slot @t2_box_bool(i1 %v18)
  call void @t2_apush(%Array* %v10, %Slot %v19)
  call void @t2_drop(%Slot %v19)
  %v22 = add i64 0, 1
  %v23 = add i64 %v11, %v22
  br label %loop1
exit3:
  call void @t2_drop_array(%Array* %v5)
  %v25 = call %Array* @t2_new_array()
  %v26 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v26, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  call void @t2_aappend(%Array* %v25, %Array* %v26)
  call void @t2_drop_array(%Array* %v26)
  %v31 = call %Slot @t2_aref(%Array* %v25)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_array(%Array* %v25)
  ret %Slot %v31
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_2_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC___DEFAULT_2(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INC___INITFIELDS(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = add i64 0, 3
  %v4 = call %Slot @t2_aget(%Array* %a0, i64 %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = add i64 0, 2
  %v7 = call %Slot @t2_aget(%Array* %a0, i64 %v6)
  call void @t2_dup(%Slot %v7)
  %v9 = add i64 0, 1
  %v10 = call %Slot @t2_aget(%Array* %a0, i64 %v9)
  call void @t2_dup(%Slot %v10)
  %v12 = call %Array* @t2_new_array()
  %v13 = add i64 0, 0
  %v14 = call %Slot @t2_aget(%Array* %a0, i64 %v13)
  call void @t2_dup(%Slot %v14)
  call void @t2_apush(%Array* %v12, %Slot %v14)
  call void @t2_drop(%Slot %v14)
  call void @t2_apush(%Array* %v12, %Slot %v10)
  call void @t2_apush(%Array* %v12, %Slot %v7)
  call void @t2_apush(%Array* %v12, %Slot %v4)
  %v21 = add i64 0, 0
  %v22 = call %Slot @t2_aget(%Array* %v12, i64 %v21)
  call void @t2_dup(%Slot %v22)
  call void @t2_cell_set(%Slot* %v0, %Slot %v22)
  call void @t2_drop(%Slot %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v12, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v12, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop(%Slot %v31)
  %v34 = add i64 0, 3
  %v35 = call %Slot @t2_aget(%Array* %v12, i64 %v34)
  call void @t2_dup(%Slot %v35)
  call void @t2_drop_array(%Array* %v12)
  call void @t2_drop(%Slot %v35)
  %v39 = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INC_21, i64 0, i64 0), i64 5)
  %v40 = call i1 @t2_hexists(%Slot %v10, %Str %v39)
  br i1 %v40, label %then1, label %else2
then1:
  call void @t2_drop(%Slot %v4)
  call void @t2_drop(%Slot %v7)
  br label %join4
else2:
  call void @t2_drop(%Slot %v10)
  %v44 = call %Str @t2_str(i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_Impl_INC_22, i64 0, i64 0), i64 76)
  %v45 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_22.box to i64))
  %v46 = call %Slot @t2_concat_s(%Slot %v45, %Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v48 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_23, i64 0, i64 0), i64 6)
  %v49 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_23.box to i64))
  %v50 = call %Slot @t2_concat_s(%Slot %v46, %Slot %v49)
  call void @t2_drop(%Slot %v46)
  %v52 = call %Slot @t2_concat_s(%Slot %v50, %Slot %v4)
  call void @t2_drop(%Slot %v50)
  call void @t2_drop(%Slot %v4)
  %v55 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_24, i64 0, i64 0), i64 2)
  %v56 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_24.box to i64))
  %v57 = call %Slot @t2_concat_s(%Slot %v52, %Slot %v56)
  call void @t2_drop(%Slot %v52)
  %v59 = call %Str @t2_slot_ustr_own(%Slot %v57)
  call void @t2_drop(%Slot %v57)
  %v61 = call %Str @t2_str(i8* getelementptr ([44 x i8], [44 x i8]* @si_Chalk_Impl_INC_25, i64 0, i64 0), i64 43)
  %v62 = call %Str @t2_die_msg(%Str %v59, %Str %v61)
  call void @t2_drop_str(%Str %v59)
  call void @t2_die_unwind(%Str %v62)
  %v65 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v65)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v65
dead3:
  unreachable
join4:
  %v68 = call %Slot @t2_hdelete(%Slot %v10, %Str %v39)
  %v69 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v69)
  %v71 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_10, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v69, %Str %v71, %Slot %v68)
  call void @t2_drop(%Slot %v68)
  %v74 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_26, i64 0, i64 0), i64 6)
  %v75 = call i1 @t2_hexists(%Slot %v10, %Str %v74)
  br i1 %v75, label %then5, label %else6
then5:
  %v76 = call %Slot @t2_hdelete(%Slot %v10, %Str %v74)
  call void @t2_drop(%Slot %v10)
  br label %join9
else6:
  call void @t2_drop(%Slot %v10)
  %v79 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v79)
  %v81 = call %Slot @fi_Chalk_Impl_INC___DEFAULT_1(%Slot %v79)
  call void @t2_drop(%Slot %v79)
  %v83 = load i1, i1* @t2_dying
  br i1 %v83, label %unwind7, label %cont8
unwind7:
  call void @t2_drop(%Slot %v69)
  call void @t2_drop(%Slot %v81)
  %v86 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v86)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v86
cont8:
  br label %join9
join9:
  %v89 = phi %Slot [ %v76, %then5 ], [ %v81, %cont8 ]
  %v90 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_27, i64 0, i64 0), i64 25)
  call void @t2_hset(%Slot %v69, %Str %v90, %Slot %v89)
  call void @t2_drop(%Slot %v89)
  %v93 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v93)
  %v95 = add i1 0, 1
  %v96 = add i1 0, 0
  store i1 %v95, i1* @t2_want
  store i1 %v96, i1* @t2_void
  %v98 = call %Slot @fi_Chalk_Impl_INC___DEFAULT_2(%Slot %v93)
  call void @t2_drop(%Slot %v93)
  %v100 = load i1, i1* @t2_dying
  br i1 %v100, label %unwind10, label %cont11
unwind10:
  call void @t2_drop(%Slot %v69)
  call void @t2_drop(%Slot %v98)
  %v103 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v103)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v103
cont11:
  %v106 = call %Slot @t2_hnew()
  %v107 = call %Array* @t2_new_array()
  %v108 = call %Array* @t2_aderef(%Slot %v98)
  call void @t2_dup_array(%Array* %v108)
  call void @t2_drop(%Slot %v98)
  call void @t2_aappend(%Array* %v107, %Array* %v108)
  call void @t2_drop_array(%Array* %v108)
  call void @t2_hfroma(%Slot %v106, %Array* %v107)
  call void @t2_drop_array(%Array* %v107)
  %v115 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_9, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v69, %Str %v115, %Slot %v106)
  call void @t2_drop(%Slot %v69)
  call void @t2_drop(%Slot %v106)
  %v119 = call %Array* @t2_new_array()
  %v120 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v119, %Array* %v120)
  call void @t2_drop_array(%Array* %v120)
  %v123 = call %Slot @t2_aref(%Array* %v119)
  call void @t2_dup(%Slot %v123)
  call void @t2_drop_array(%Array* %v119)
  %v126 = call %Slot @t2_slot(i8 0, i64 0)
  %v127 = select i1 %v1, %Slot %v123, %Slot %v126
  call void @t2_dup(%Slot %v127)
  call void @t2_drop(%Slot %v123)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v127
}

define internal %Slot @fi_Chalk_Impl_INC___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INC___INITFIELDS(%Array* %args)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INC_enter(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 1
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_9, i64 0, i64 0), i64 27)
  %v6 = call %Slot @t2_hget(%Slot %a0, %Str %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_hset(%Slot %v6, %Str %v4, %Slot %v3)
  call void @t2_drop(%Slot %v6)
  call void @t2_drop_str(%Str %v4)
  call void @t2_drop(%Slot %v3)
  %v12 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v12
}

define internal %Slot @fi_Chalk_Impl_INC_enter_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_19, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_enter(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_20, i64 0, i64 0), i64 16)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = call %Array* @t2_new_args()
  %v38 = call %Slot @t2_sref(%Slot* %v2)
  call void @t2_dup(%Slot %v38)
  call void @t2_apush_alias(%Array* %v37, %Slot %v38)
  call void @t2_drop(%Slot %v38)
  %v42 = call %Slot @t2_fresh(%Slot %v11)
  call void @t2_apush_alias(%Array* %v37, %Slot %v42)
  call void @t2_drop(%Slot %v42)
  %v45 = call %Slot @t2_sref(%Slot* %v1)
  call void @t2_dup(%Slot %v45)
  call void @t2_apush_alias(%Array* %v37, %Slot %v45)
  call void @t2_drop(%Slot %v45)
  %v49 = call %Slot @t2_sref(%Slot* %v0)
  call void @t2_dup(%Slot %v49)
  call void @t2_apush_alias(%Array* %v37, %Slot %v49)
  call void @t2_drop(%Slot %v49)
  %v53 = add i1 0, 0
  %v54 = add i1 0, 1
  store i1 %v53, i1* @t2_want
  store i1 %v54, i1* @t2_void
  %v56 = call %Slot @fi_Chalk_Impl_INC___INITFIELDS(%Array* %v37)
  call void @t2_drop_array(%Array* %v37)
  call void @t2_drop(%Slot %v56)
  %v59 = load i1, i1* @t2_dying
  br i1 %v59, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v61 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v61)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v61
cont2:
  %v66 = call i64 @t2_hcount(%Slot %v11)
  %v67 = call i1 @t2_truth_i64(i64 %v66)
  br i1 %v67, label %then3, label %else5
then3:
  %v68 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_INC_28, i64 0, i64 0), i64 60)
  %v69 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v71 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_29, i64 0, i64 0), i64 2)
  %v72 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_29.box to i64))
  %v73 = call %Slot @t2_join_s(%Slot %v72, %Array* %v69)
  call void @t2_drop_array(%Array* %v69)
  %v75 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_28.box to i64))
  %v76 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v73)
  call void @t2_drop(%Slot %v73)
  %v78 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INC_30, i64 0, i64 0), i64 4)
  %v79 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_30.box to i64))
  %v80 = call %Slot @t2_concat_s(%Slot %v76, %Slot %v79)
  call void @t2_drop(%Slot %v76)
  %v82 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v82)
  %v84 = call %Slot @t2_concat_s(%Slot %v80, %Slot %v82)
  call void @t2_drop(%Slot %v80)
  call void @t2_drop(%Slot %v82)
  %v87 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_23, i64 0, i64 0), i64 6)
  %v88 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_23.box to i64))
  %v89 = call %Slot @t2_concat_s(%Slot %v84, %Slot %v88)
  call void @t2_drop(%Slot %v84)
  %v91 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v91)
  %v93 = call %Slot @t2_concat_s(%Slot %v89, %Slot %v91)
  call void @t2_drop(%Slot %v89)
  call void @t2_drop(%Slot %v91)
  %v96 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_24, i64 0, i64 0), i64 2)
  %v97 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_24.box to i64))
  %v98 = call %Slot @t2_concat_s(%Slot %v93, %Slot %v97)
  call void @t2_drop(%Slot %v93)
  %v100 = call %Str @t2_slot_ustr_own(%Slot %v98)
  call void @t2_drop(%Slot %v98)
  %v102 = call %Str @t2_str(i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_Impl_INC_31, i64 0, i64 0), i64 34)
  %v103 = call %Str @t2_die_msg(%Str %v100, %Str %v102)
  call void @t2_drop_str(%Str %v100)
  call void @t2_die_unwind(%Str %v103)
  %v106 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v106)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v106
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v112 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v112)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v112
}

define internal %Slot @fi_Chalk_Impl_INC_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INC_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_INC_2, i64 0, i64 0), i64 28)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_2.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a0)
  %v5 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_INC_3, i64 0, i64 0), i64 1)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_3.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_slot_str_own(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  call void @t2_eprint(%Str %v9)
  call void @t2_drop_str(%Str %v9)
  %v13 = add i64 0, 1
  %v14 = add i64 0, 255
  call void @t2_exit(i64 %v14)
  unreachable
dead1:
  unreachable
}

define internal %Slot @fi_Chalk_Impl_INC_refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::INPUT_RECORD_SEPARATOR
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1 = private unnamed_addr constant [43 x i8] c"Chalk::Impl::INPUT_RECORD_SEPARATOR::STORE\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_2 = private unnamed_addr constant [36 x i8] c"Chalk::Impl::INPUT_RECORD_SEPARATOR\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3 = private unnamed_addr constant [80 x i8] c"Unrecognized parameters for \22Chalk::Impl::INPUT_RECORD_SEPARATOR\22 constructor: \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3.box = private constant %Str { i8* getelementptr ([80 x i8], [80 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3, i64 0, i64 0), i64 79, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_8 = private unnamed_addr constant [54 x i8] c" at Chalk::Impl::INPUT_RECORD_SEPARATOR::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_rs_get()
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v4)
  ret %Slot %v4
cont2:
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $value
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  call void @t2_rs_set(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  %v7 = load i1, i1* @t2_dying
  br i1 %v7, label %unwind1, label %cont2
unwind1:
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v8)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v8
cont2:
  %v11 = call %Array* @t2_new_array()
  %v12 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v11, %Array* %v12)
  call void @t2_drop_array(%Array* %v12)
  %v15 = call %Slot @t2_aref(%Array* %v11)
  call void @t2_dup(%Slot %v15)
  call void @t2_drop_array(%Array* %v11)
  %v18 = call %Slot @t2_slot(i8 0, i64 0)
  %v19 = select i1 %v1, %Slot %v15, %Slot %v18
  call void @t2_dup(%Slot %v19)
  call void @t2_drop(%Slot %v15)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v19
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([43 x i8], [43 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1, i64 0, i64 0), i64 42)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  call void @t2_drop_array(%Array* %v3)
  %v6 = call %Slot @t2_aref(%Array* %v2)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop_array(%Array* %v2)
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  %v10 = select i1 %v0, %Slot %v6, %Slot %v9
  call void @t2_dup(%Slot %v10)
  call void @t2_drop(%Slot %v6)
  ret %Slot %v10
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_2, i64 0, i64 0), i64 35)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v40 = add i1 0, 0
  %v41 = add i1 0, 1
  store i1 %v40, i1* @t2_want
  store i1 %v41, i1* @t2_void
  %v43 = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS()
  call void @t2_drop(%Slot %v43)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([80 x i8], [80 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3, i64 0, i64 0), i64 79)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v74)
  call void @t2_drop(%Slot %v70)
  %v77 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v77)
  %v79 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v77)
  call void @t2_drop(%Slot %v75)
  call void @t2_drop(%Slot %v77)
  %v82 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7, i64 0, i64 0), i64 2)
  %v83 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7.box to i64))
  %v84 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v83)
  call void @t2_drop(%Slot %v79)
  %v86 = call %Str @t2_slot_ustr_own(%Slot %v84)
  call void @t2_drop(%Slot %v84)
  %v88 = call %Str @t2_str(i8* getelementptr ([54 x i8], [54 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_8, i64 0, i64 0), i64 53)
  %v89 = call %Str @t2_die_msg(%Str %v86, %Str %v88)
  call void @t2_drop_str(%Str %v86)
  call void @t2_die_unwind(%Str %v89)
  %v92 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v92)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v92
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v98 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v98)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v98
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::OS_ERROR
@si_Chalk_Impl_OS_ERROR_1 = private unnamed_addr constant [29 x i8] c"Chalk::Impl::OS_ERROR::STORE\00"
@si_Chalk_Impl_OS_ERROR_2 = private unnamed_addr constant [22 x i8] c"Chalk::Impl::OS_ERROR\00"
@si_Chalk_Impl_OS_ERROR_3 = private unnamed_addr constant [66 x i8] c"Unrecognized parameters for \22Chalk::Impl::OS_ERROR\22 constructor: \00"
@si_Chalk_Impl_OS_ERROR_3.box = private constant %Str { i8* getelementptr ([66 x i8], [66 x i8]* @si_Chalk_Impl_OS_ERROR_3, i64 0, i64 0), i64 65, i8 0 }
@si_Chalk_Impl_OS_ERROR_4 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_OS_ERROR_4.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_4, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_OS_ERROR_5 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_OS_ERROR_5.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_OS_ERROR_5, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_OS_ERROR_6 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_OS_ERROR_6.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_OS_ERROR_6, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_OS_ERROR_7 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_OS_ERROR_7.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_7, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_OS_ERROR_8 = private unnamed_addr constant [40 x i8] c" at Chalk::Impl::OS_ERROR::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_OS_ERROR_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_errno_str()
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v4)
  ret %Slot %v4
cont2:
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $value
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  %v6 = call i64 @t2_slot_i64(%Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v8.a0 = trunc i64 %v6 to i32
  call void @t2_set_errno(i32 %v8.a0)
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  %v9 = load i1, i1* @t2_dying
  br i1 %v9, label %unwind1, label %cont2
unwind1:
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v10)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v10
cont2:
  %v13 = call %Array* @t2_new_array()
  %v14 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v13, %Array* %v14)
  call void @t2_drop_array(%Array* %v14)
  %v17 = call %Slot @t2_aref(%Array* %v13)
  call void @t2_dup(%Slot %v17)
  call void @t2_drop_array(%Array* %v13)
  %v20 = call %Slot @t2_slot(i8 0, i64 0)
  %v21 = select i1 %v1, %Slot %v17, %Slot %v20
  call void @t2_dup(%Slot %v21)
  call void @t2_drop(%Slot %v17)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v21
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_OS_ERROR_1, i64 0, i64 0), i64 28)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  call void @t2_drop_array(%Array* %v3)
  %v6 = call %Slot @t2_aref(%Array* %v2)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop_array(%Array* %v2)
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  %v10 = select i1 %v0, %Slot %v6, %Slot %v9
  call void @t2_dup(%Slot %v10)
  call void @t2_drop(%Slot %v6)
  ret %Slot %v10
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([22 x i8], [22 x i8]* @si_Chalk_Impl_OS_ERROR_2, i64 0, i64 0), i64 21)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v40 = add i1 0, 0
  %v41 = add i1 0, 1
  store i1 %v40, i1* @t2_want
  store i1 %v41, i1* @t2_void
  %v43 = call %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS()
  call void @t2_drop(%Slot %v43)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([66 x i8], [66 x i8]* @si_Chalk_Impl_OS_ERROR_3, i64 0, i64 0), i64 65)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_4, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_4.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_3.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_OS_ERROR_5, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_5.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_OS_ERROR_6, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_6.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v74)
  call void @t2_drop(%Slot %v70)
  %v77 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v77)
  %v79 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v77)
  call void @t2_drop(%Slot %v75)
  call void @t2_drop(%Slot %v77)
  %v82 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_7, i64 0, i64 0), i64 2)
  %v83 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_7.box to i64))
  %v84 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v83)
  call void @t2_drop(%Slot %v79)
  %v86 = call %Str @t2_slot_ustr_own(%Slot %v84)
  call void @t2_drop(%Slot %v84)
  %v88 = call %Str @t2_str(i8* getelementptr ([40 x i8], [40 x i8]* @si_Chalk_Impl_OS_ERROR_8, i64 0, i64 0), i64 39)
  %v89 = call %Str @t2_die_msg(%Str %v86, %Str %v88)
  call void @t2_drop_str(%Str %v86)
  call void @t2_die_unwind(%Str %v89)
  %v92 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v92)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v92
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v98 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v98)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v98
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::PROCESS_ID
@si_Chalk_Impl_PROCESS_ID_1 = private unnamed_addr constant [36 x i8] c"Chalk::Impl::PROCESS_ID::$is_stored\00"
@si_Chalk_Impl_PROCESS_ID_2 = private unnamed_addr constant [33 x i8] c"Chalk::Impl::PROCESS_ID::$stored\00"
@si_Chalk_Impl_PROCESS_ID_3 = private unnamed_addr constant [31 x i8] c"Chalk::Impl::PROCESS_ID::STORE\00"
@si_Chalk_Impl_PROCESS_ID_4 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::PROCESS_ID\00"
@si_Chalk_Impl_PROCESS_ID_5 = private unnamed_addr constant [68 x i8] c"Unrecognized parameters for \22Chalk::Impl::PROCESS_ID\22 constructor: \00"
@si_Chalk_Impl_PROCESS_ID_5.box = private constant %Str { i8* getelementptr ([68 x i8], [68 x i8]* @si_Chalk_Impl_PROCESS_ID_5, i64 0, i64 0), i64 67, i8 0 }
@si_Chalk_Impl_PROCESS_ID_6 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_PROCESS_ID_6.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_6, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_PROCESS_ID_7 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_PROCESS_ID_7.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_PROCESS_ID_7, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_PROCESS_ID_8 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_PROCESS_ID_8.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_PROCESS_ID_8, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_PROCESS_ID_9 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_PROCESS_ID_9.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_9, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_PROCESS_ID_10 = private unnamed_addr constant [42 x i8] c" at Chalk::Impl::PROCESS_ID::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_PROCESS_ID_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 35)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call i1 @t2_truth_slot(%Slot %v3)
  call void @t2_drop(%Slot %v3)
  br i1 %v5, label %then1, label %else2
then1:
  %v7 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 32)
  %v8 = call %Slot @t2_hget(%Slot %a0, %Str %v7)
  call void @t2_dup(%Slot %v8)
  %v10 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v10, %Slot %v8)
  %v12 = call %Slot @t2_aref(%Array* %v10)
  call void @t2_dup(%Slot %v12)
  call void @t2_drop_array(%Array* %v10)
  %v15 = select i1 %v0, %Slot %v12, %Slot %v8
  call void @t2_dup(%Slot %v15)
  call void @t2_drop(%Slot %v12)
  call void @t2_drop(%Slot %v8)
  br label %join5
else2:
  %v19.r = call i32 @getpid()
  %v19.x = sext i32 %v19.r to i64
  %v19 = call %Slot @t2_box_i64(i64 %v19.x)
  %v20 = load i1, i1* @t2_dying
  br i1 %v20, label %unwind3, label %cont4
unwind3:
  %v21 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v21)
  ret %Slot %v21
cont4:
  call void @t2_dup(%Slot %v19)
  br label %join5
join5:
  %v24 = phi %Slot [ %v15, %then1 ], [ %v19, %cont4 ]
  ret %Slot %v24
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 32)
  call void @t2_hset(%Slot %a0, %Str %v2, %Slot %a1)
  %v4 = add i1 0, 1
  %v5 = call %Slot @t2_box_bool(i1 %v4)
  %v6 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %a0, %Str %v6, %Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Array* @t2_new_array()
  %v10 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v9, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v13 = call %Slot @t2_aref(%Array* %v9)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop_array(%Array* %v9)
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  %v17 = select i1 %v0, %Slot %v13, %Slot %v16
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v13)
  ret %Slot %v17
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_PROCESS_ID_3, i64 0, i64 0), i64 30)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v8 = add i64 0, 0
  %v9 = call %Slot @t2_aget(%Array* %v3, i64 %v8)
  call void @t2_dup(%Slot %v9)
  call void @t2_cell_set(%Slot* %v0, %Slot %v9)
  %v12 = add i64 0, 1
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v16 = add i64 0, 2
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v17)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  call void @t2_dup(%Slot %v21)
  call void @t2_drop_array(%Array* %v3)
  call void @t2_drop(%Slot %v21)
  %v25 = call %Slot @t2_slot(i8 0, i64 0)
  %v26 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 32)
  call void @t2_hset(%Slot %v9, %Str %v26, %Slot %v25)
  %v28 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v28)
  %v30 = call %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %v28)
  call void @t2_drop(%Slot %v28)
  %v32 = load i1, i1* @t2_dying
  br i1 %v32, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v9)
  call void @t2_drop(%Slot %v30)
  %v35 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v35)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v35
cont2:
  %v38 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %v9, %Str %v38, %Slot %v30)
  call void @t2_drop(%Slot %v9)
  call void @t2_drop(%Slot %v30)
  %v42 = call %Array* @t2_new_array()
  %v43 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v42, %Array* %v43)
  call void @t2_drop_array(%Array* %v43)
  %v46 = call %Slot @t2_aref(%Array* %v42)
  call void @t2_dup(%Slot %v46)
  call void @t2_drop_array(%Array* %v42)
  %v49 = select i1 %v1, %Slot %v46, %Slot %v25
  call void @t2_dup(%Slot %v49)
  call void @t2_drop(%Slot %v46)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v49
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  call void @t2_dup(%Slot %a3)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  call void @t2_drop(%Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_PROCESS_ID_4, i64 0, i64 0), i64 23)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v23, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v31)
  %v35 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v35)
  %v37 = add i1 0, 0
  %v38 = add i1 0, 1
  store i1 %v37, i1* @t2_want
  store i1 %v38, i1* @t2_void
  %v40 = call %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS(%Slot %v35, %Slot %v11, %Slot %v27, %Slot %v31)
  call void @t2_drop(%Slot %v35)
  call void @t2_drop(%Slot %v27)
  call void @t2_drop(%Slot %v31)
  call void @t2_drop(%Slot %v40)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([68 x i8], [68 x i8]* @si_Chalk_Impl_PROCESS_ID_5, i64 0, i64 0), i64 67)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_6, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_6.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_5.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_PROCESS_ID_7, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_7.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_PROCESS_ID_8, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_8.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v74)
  call void @t2_drop(%Slot %v70)
  %v77 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v77)
  %v79 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v77)
  call void @t2_drop(%Slot %v75)
  call void @t2_drop(%Slot %v77)
  %v82 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_9, i64 0, i64 0), i64 2)
  %v83 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_9.box to i64))
  %v84 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v83)
  call void @t2_drop(%Slot %v79)
  %v86 = call %Str @t2_slot_ustr_own(%Slot %v84)
  call void @t2_drop(%Slot %v84)
  %v88 = call %Str @t2_str(i8* getelementptr ([42 x i8], [42 x i8]* @si_Chalk_Impl_PROCESS_ID_10, i64 0, i64 0), i64 41)
  %v89 = call %Str @t2_die_msg(%Str %v86, %Str %v88)
  call void @t2_drop_str(%Str %v86)
  call void @t2_die_unwind(%Str %v89)
  %v92 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v92)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v92
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v98 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v98)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v98
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::REAL_USER_ID
@si_Chalk_Impl_REAL_USER_ID_1 = private unnamed_addr constant [33 x i8] c"Chalk::Impl::REAL_USER_ID::STORE\00"
@si_Chalk_Impl_REAL_USER_ID_2 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::REAL_USER_ID\00"
@si_Chalk_Impl_REAL_USER_ID_3 = private unnamed_addr constant [70 x i8] c"Unrecognized parameters for \22Chalk::Impl::REAL_USER_ID\22 constructor: \00"
@si_Chalk_Impl_REAL_USER_ID_3.box = private constant %Str { i8* getelementptr ([70 x i8], [70 x i8]* @si_Chalk_Impl_REAL_USER_ID_3, i64 0, i64 0), i64 69, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_4 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_REAL_USER_ID_4.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_4, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_5 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_REAL_USER_ID_5.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_REAL_USER_ID_5, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_6 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_REAL_USER_ID_6.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_REAL_USER_ID_6, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_7 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_REAL_USER_ID_7.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_7, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_8 = private unnamed_addr constant [44 x i8] c" at Chalk::Impl::REAL_USER_ID::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2.r = call i32 @getuid()
  %v2.x = zext i32 %v2.r to i64
  %v2 = call %Slot @t2_box_i64(i64 %v2.x)
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v4)
  ret %Slot %v4
cont2:
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $value
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  %v6 = call i64 @t2_slot_i64(%Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v8 = add i64 0, -1
  %v9.a0 = trunc i64 %v6 to i32
  %v9.a1 = trunc i64 %v8 to i32
  %v9.r = call i32 @setreuid(i32 %v9.a0, i32 %v9.a1)
  %v9.x = sext i32 %v9.r to i64
  %v9 = call %Slot @t2_box_i64(i64 %v9.x)
  %v10 = load i1, i1* @t2_dying
  br i1 %v10, label %unwind1, label %cont2
unwind1:
  %v11 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v11)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v11
cont2:
  %v14 = call %Array* @t2_new_array()
  %v15 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v14, %Array* %v15)
  call void @t2_drop_array(%Array* %v15)
  %v18 = call %Slot @t2_aref(%Array* %v14)
  call void @t2_dup(%Slot %v18)
  call void @t2_drop_array(%Array* %v14)
  %v21 = call %Slot @t2_slot(i8 0, i64 0)
  %v22 = select i1 %v1, %Slot %v18, %Slot %v21
  call void @t2_dup(%Slot %v22)
  call void @t2_drop(%Slot %v18)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v22
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_REAL_USER_ID_1, i64 0, i64 0), i64 32)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  call void @t2_drop_array(%Array* %v3)
  %v6 = call %Slot @t2_aref(%Array* %v2)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop_array(%Array* %v2)
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  %v10 = select i1 %v0, %Slot %v6, %Slot %v9
  call void @t2_dup(%Slot %v10)
  call void @t2_drop(%Slot %v6)
  ret %Slot %v10
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_REAL_USER_ID_2, i64 0, i64 0), i64 25)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v40 = add i1 0, 0
  %v41 = add i1 0, 1
  store i1 %v40, i1* @t2_want
  store i1 %v41, i1* @t2_void
  %v43 = call %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS()
  call void @t2_drop(%Slot %v43)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([70 x i8], [70 x i8]* @si_Chalk_Impl_REAL_USER_ID_3, i64 0, i64 0), i64 69)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_4, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_4.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_3.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_REAL_USER_ID_5, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_5.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_REAL_USER_ID_6, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_6.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v74)
  call void @t2_drop(%Slot %v70)
  %v77 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v77)
  %v79 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v77)
  call void @t2_drop(%Slot %v75)
  call void @t2_drop(%Slot %v77)
  %v82 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_7, i64 0, i64 0), i64 2)
  %v83 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_7.box to i64))
  %v84 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v83)
  call void @t2_drop(%Slot %v79)
  %v86 = call %Str @t2_slot_ustr_own(%Slot %v84)
  call void @t2_drop(%Slot %v84)
  %v88 = call %Str @t2_str(i8* getelementptr ([44 x i8], [44 x i8]* @si_Chalk_Impl_REAL_USER_ID_8, i64 0, i64 0), i64 43)
  %v89 = call %Str @t2_die_msg(%Str %v86, %Str %v88)
  call void @t2_drop_str(%Str %v86)
  call void @t2_die_unwind(%Str %v89)
  %v92 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v92)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v92
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v98 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v98)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v98
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::SIG
@si_Chalk_Impl_SIG_1 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::refuse\00"
@si_Chalk_Impl_SIG_2 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_Impl_SIG_2.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_SIG_2, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_Impl_SIG_3 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_Impl_SIG_3.box = private constant %Str { i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_SIG_3, i64 0, i64 0), i64 1, i8 0 }
@si_Chalk_Impl_SIG_4 = private unnamed_addr constant [31 x i8] c"%SIG emptied or assigned whole\00"
@si_Chalk_Impl_SIG_4.box = private constant %Str { i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_SIG_4, i64 0, i64 0), i64 30, i8 0 }
@si_Chalk_Impl_SIG_5 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::DELETE\00"
@si_Chalk_Impl_SIG_6 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::SIG::%handler\00"
@si_Chalk_Impl_SIG_7 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::EXISTS\00"
@si_Chalk_Impl_SIG_8 = private unnamed_addr constant [9 x i8] c"__WARN__\00"
@si_Chalk_Impl_SIG_8.box = private constant %Str { i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_SIG_8, i64 0, i64 0), i64 8, i8 0 }
@si_Chalk_Impl_SIG_9 = private unnamed_addr constant [8 x i8] c"__DIE__\00"
@si_Chalk_Impl_SIG_9.box = private constant %Str { i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 7, i8 0 }
@si_Chalk_Impl_SIG_10 = private unnamed_addr constant [25 x i8] c"an exists of the signal \00"
@si_Chalk_Impl_SIG_10.box = private constant %Str { i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_10, i64 0, i64 0), i64 24, i8 0 }
@si_Chalk_Impl_SIG_11 = private unnamed_addr constant [51 x i8] c" in %SIG (which signals there are is the system's)\00"
@si_Chalk_Impl_SIG_11.box = private constant %Str { i8* getelementptr ([51 x i8], [51 x i8]* @si_Chalk_Impl_SIG_11, i64 0, i64 0), i64 50, i8 0 }
@si_Chalk_Impl_SIG_12 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::SIG::FETCH\00"
@si_Chalk_Impl_SIG_13 = private unnamed_addr constant [59 x i8] c"the keys of %SIG (which signals there are is the system's)\00"
@si_Chalk_Impl_SIG_13.box = private constant %Str { i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_13, i64 0, i64 0), i64 58, i8 0 }
@si_Chalk_Impl_SIG_14 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::SIG::NEXTKEY\00"
@si_Chalk_Impl_SIG_15 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::SIG::STORE\00"
@si_Chalk_Impl_SIG_16 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::SIG\00"
@si_Chalk_Impl_SIG_17 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::SIG\22 constructor: \00"
@si_Chalk_Impl_SIG_17.box = private constant %Str { i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_SIG_17, i64 0, i64 0), i64 60, i8 0 }
@si_Chalk_Impl_SIG_18 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_SIG_18.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_18, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_SIG_19 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_SIG_19.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_SIG_19, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_SIG_20 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_SIG_20.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_SIG_20, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_SIG_21 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_SIG_21.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_21, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_SIG_22 = private unnamed_addr constant [35 x i8] c" at Chalk::Impl::SIG::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_SIG_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_SIG_4, i64 0, i64 0), i64 30)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_4.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_SIG_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_SIG_CLEAR(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Str @t2_slot_key(%Slot %a1)
  %v6 = call %Slot @t2_hdelete(%Slot %v3, %Str %v5)
  call void @t2_drop(%Slot %v3)
  call void @t2_drop_str(%Str %v5)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_SIG_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_5, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_SIG_DELETE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Str @t2_slot_key(%Slot %a1)
  %v6 = call i1 @t2_hexists(%Slot %v3, %Str %v5)
  call void @t2_drop(%Slot %v3)
  call void @t2_drop_str(%Str %v5)
  br i1 %v6, label %then1, label %else2
then1:
  %v9 = add i1 0, 1
  %v10 = call %Slot @t2_box_bool(i1 %v9)
  %v11 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v11, %Slot %v10)
  %v13 = call %Slot @t2_aref(%Array* %v11)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop_array(%Array* %v11)
  %v16 = select i1 %v0, %Slot %v13, %Slot %v10
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v13)
  call void @t2_drop(%Slot %v10)
  br label %join11
else2:
  %v20 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_SIG_8, i64 0, i64 0), i64 8)
  %v21 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_8.box to i64))
  %v22 = call i64 @t2_strcmp_s(%Slot %a1, %Slot %v21)
  %v23 = add i64 0, 0
  %v24 = icmp eq i64 %v22, %v23
  br i1 %v24, label %then3, label %else4
then3:
  br label %join5
else4:
  %v25 = call %Str @t2_str(i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 7)
  %v26 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_9.box to i64))
  %v27 = call i64 @t2_strcmp_s(%Slot %a1, %Slot %v26)
  %v28 = add i64 0, 0
  %v29 = icmp eq i64 %v27, %v28
  br label %join5
join5:
  %v30 = phi i1 [ %v24, %then3 ], [ %v29, %else4 ]
  br i1 %v30, label %then6, label %else7
then6:
  %v31 = add i1 0, 0
  %v32 = call %Slot @t2_box_bool(i1 %v31)
  %v33 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v33, %Slot %v32)
  %v35 = call %Slot @t2_aref(%Array* %v33)
  call void @t2_dup(%Slot %v35)
  call void @t2_drop_array(%Array* %v33)
  %v38 = select i1 %v0, %Slot %v35, %Slot %v32
  call void @t2_dup(%Slot %v38)
  call void @t2_drop(%Slot %v35)
  call void @t2_drop(%Slot %v32)
  br label %join10
else7:
  %v42 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_10, i64 0, i64 0), i64 24)
  %v43 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_10.box to i64))
  %v44 = call %Slot @t2_concat_s(%Slot %v43, %Slot %a1)
  %v45 = call %Str @t2_str(i8* getelementptr ([51 x i8], [51 x i8]* @si_Chalk_Impl_SIG_11, i64 0, i64 0), i64 50)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_11.box to i64))
  %v47 = call %Slot @t2_concat_s(%Slot %v44, %Slot %v46)
  call void @t2_drop(%Slot %v44)
  %v49 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = load i1, i1* @t2_dying
  br i1 %v51, label %unwind8, label %cont9
unwind8:
  call void @t2_drop(%Slot %v49)
  %v53 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v53)
  ret %Slot %v53
cont9:
  %v55 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v55, %Slot %v49)
  %v57 = call %Slot @t2_aref(%Array* %v55)
  call void @t2_dup(%Slot %v57)
  call void @t2_drop_array(%Array* %v55)
  %v60 = select i1 %v0, %Slot %v57, %Slot %v49
  call void @t2_dup(%Slot %v60)
  call void @t2_drop(%Slot %v57)
  call void @t2_drop(%Slot %v49)
  br label %join10
join10:
  %v64 = phi %Slot [ %v38, %then6 ], [ %v60, %cont9 ]
  br label %join11
join11:
  %v65 = phi %Slot [ %v16, %then1 ], [ %v64, %join10 ]
  ret %Slot %v65
}

define internal %Slot @fi_Chalk_Impl_SIG_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_7, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_SIG_EXISTS(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_SIG_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Str @t2_slot_key(%Slot %a1)
  %v6 = call %Slot @t2_hget(%Slot %v3, %Str %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v3)
  call void @t2_drop_str(%Str %v5)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_SIG_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_SIG_12, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_SIG_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_13, i64 0, i64 0), i64 58)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_13.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_SIG_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_SIG_FIRSTKEY(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_13, i64 0, i64 0), i64 58)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_13.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_SIG_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_SIG_14, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_SIG_NEXTKEY(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_slot_key(%Slot %a1)
  %v3 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  call void @t2_hset(%Slot %v4, %Str %v2, %Slot %a2)
  call void @t2_drop(%Slot %v4)
  call void @t2_drop_str(%Str %v2)
  %v9 = call %Array* @t2_new_array()
  %v10 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v9, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v13 = call %Slot @t2_aref(%Array* %v9)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop_array(%Array* %v9)
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  %v17 = select i1 %v0, %Slot %v13, %Slot %v16
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v13)
  ret %Slot %v17
}

define internal %Slot @fi_Chalk_Impl_SIG_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_SIG_15, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_Impl_SIG_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_SIG___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v8 = add i64 0, 0
  %v9 = call %Slot @t2_aget(%Array* %v3, i64 %v8)
  call void @t2_dup(%Slot %v9)
  call void @t2_cell_set(%Slot* %v0, %Slot %v9)
  %v12 = add i64 0, 1
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v16 = add i64 0, 2
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v17)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  call void @t2_dup(%Slot %v21)
  call void @t2_drop_array(%Array* %v3)
  call void @t2_drop(%Slot %v21)
  %v25 = call %Slot @t2_hnew()
  %v26 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v9, %Str %v26, %Slot %v25)
  call void @t2_drop(%Slot %v9)
  call void @t2_drop(%Slot %v25)
  %v30 = call %Array* @t2_new_array()
  %v31 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v30, %Array* %v31)
  call void @t2_drop_array(%Array* %v31)
  %v34 = call %Slot @t2_aref(%Array* %v30)
  call void @t2_dup(%Slot %v34)
  call void @t2_drop_array(%Array* %v30)
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  %v38 = select i1 %v1, %Slot %v34, %Slot %v37
  call void @t2_dup(%Slot %v38)
  call void @t2_drop(%Slot %v34)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v38
}

define internal %Slot @fi_Chalk_Impl_SIG___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  call void @t2_dup(%Slot %a3)
  %r = call %Slot @fi_Chalk_Impl_SIG___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  call void @t2_drop(%Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_SIG_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_16, i64 0, i64 0), i64 16)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v23, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v31)
  %v35 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v35)
  %v37 = add i1 0, 0
  %v38 = add i1 0, 1
  store i1 %v37, i1* @t2_want
  store i1 %v38, i1* @t2_void
  %v40 = call %Slot @fi_Chalk_Impl_SIG___INITFIELDS(%Slot %v35, %Slot %v11, %Slot %v27, %Slot %v31)
  call void @t2_drop(%Slot %v35)
  call void @t2_drop(%Slot %v27)
  call void @t2_drop(%Slot %v31)
  call void @t2_drop(%Slot %v40)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_SIG_17, i64 0, i64 0), i64 60)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_18, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_18.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_17.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_SIG_19, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_19.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_SIG_20, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_20.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v74)
  call void @t2_drop(%Slot %v70)
  %v77 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v77)
  %v79 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v77)
  call void @t2_drop(%Slot %v75)
  call void @t2_drop(%Slot %v77)
  %v82 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_21, i64 0, i64 0), i64 2)
  %v83 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_21.box to i64))
  %v84 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v83)
  call void @t2_drop(%Slot %v79)
  %v86 = call %Str @t2_slot_ustr_own(%Slot %v84)
  call void @t2_drop(%Slot %v84)
  %v88 = call %Str @t2_str(i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_Impl_SIG_22, i64 0, i64 0), i64 34)
  %v89 = call %Str @t2_die_msg(%Str %v86, %Str %v88)
  call void @t2_drop_str(%Str %v86)
  call void @t2_die_unwind(%Str %v89)
  %v92 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v92)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v92
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v98 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v98)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v98
}

define internal %Slot @fi_Chalk_Impl_SIG_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_SIG_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_SIG_2, i64 0, i64 0), i64 28)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_2.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a0)
  %v5 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_SIG_3, i64 0, i64 0), i64 1)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_3.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_slot_str_own(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  call void @t2_eprint(%Str %v9)
  call void @t2_drop_str(%Str %v9)
  %v13 = add i64 0, 1
  %v14 = add i64 0, 255
  call void @t2_exit(i64 %v14)
  unreachable
dead1:
  unreachable
}

define internal %Slot @fi_Chalk_Impl_SIG_refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::Scalar
@si_Chalk_Impl_Scalar_1 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::Scalar::$value\00"
@si_Chalk_Impl_Scalar_2 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::Scalar::STORE\00"
@si_Chalk_Impl_Scalar_3 = private unnamed_addr constant [20 x i8] c"Chalk::Impl::Scalar\00"
@si_Chalk_Impl_Scalar_4 = private unnamed_addr constant [64 x i8] c"Unrecognized parameters for \22Chalk::Impl::Scalar\22 constructor: \00"
@si_Chalk_Impl_Scalar_4.box = private constant %Str { i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_Scalar_4, i64 0, i64 0), i64 63, i8 0 }
@si_Chalk_Impl_Scalar_5 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_Scalar_5.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_5, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Scalar_6 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_Scalar_6.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Scalar_6, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_Scalar_7 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_Scalar_7.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Scalar_7, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_Scalar_8 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_Scalar_8.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_8, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Scalar_9 = private unnamed_addr constant [38 x i8] c" at Chalk::Impl::Scalar::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_Scalar_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_Impl_Scalar_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_Scalar_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Scalar_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %a0, %Str %v2, %Slot %a1)
  %v4 = call %Array* @t2_new_array()
  %v5 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v4, %Array* %v5)
  call void @t2_drop_array(%Array* %v5)
  %v8 = call %Slot @t2_aref(%Array* %v4)
  call void @t2_dup(%Slot %v8)
  call void @t2_drop_array(%Array* %v4)
  %v11 = call %Slot @t2_slot(i8 0, i64 0)
  %v12 = select i1 %v0, %Slot %v8, %Slot %v11
  call void @t2_dup(%Slot %v12)
  call void @t2_drop(%Slot %v8)
  ret %Slot %v12
}

define internal %Slot @fi_Chalk_Impl_Scalar_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_Scalar_2, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Scalar_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Scalar___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v8 = add i64 0, 0
  %v9 = call %Slot @t2_aget(%Array* %v3, i64 %v8)
  call void @t2_dup(%Slot %v9)
  call void @t2_cell_set(%Slot* %v0, %Slot %v9)
  %v12 = add i64 0, 1
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v16 = add i64 0, 2
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v17)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  call void @t2_dup(%Slot %v21)
  call void @t2_drop_array(%Array* %v3)
  call void @t2_drop(%Slot %v21)
  %v25 = call %Slot @t2_slot(i8 0, i64 0)
  %v26 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v9, %Str %v26, %Slot %v25)
  call void @t2_drop(%Slot %v9)
  %v29 = call %Array* @t2_new_array()
  %v30 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v29, %Array* %v30)
  call void @t2_drop_array(%Array* %v30)
  %v33 = call %Slot @t2_aref(%Array* %v29)
  call void @t2_dup(%Slot %v33)
  call void @t2_drop_array(%Array* %v29)
  %v36 = select i1 %v1, %Slot %v33, %Slot %v25
  call void @t2_dup(%Slot %v36)
  call void @t2_drop(%Slot %v33)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v36
}

define internal %Slot @fi_Chalk_Impl_Scalar___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  call void @t2_dup(%Slot %a3)
  %r = call %Slot @fi_Chalk_Impl_Scalar___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  call void @t2_drop(%Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Scalar_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_Impl_Scalar_3, i64 0, i64 0), i64 19)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v23, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v31)
  %v35 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v35)
  %v37 = add i1 0, 0
  %v38 = add i1 0, 1
  store i1 %v37, i1* @t2_want
  store i1 %v38, i1* @t2_void
  %v40 = call %Slot @fi_Chalk_Impl_Scalar___INITFIELDS(%Slot %v35, %Slot %v11, %Slot %v27, %Slot %v31)
  call void @t2_drop(%Slot %v35)
  call void @t2_drop(%Slot %v27)
  call void @t2_drop(%Slot %v31)
  call void @t2_drop(%Slot %v40)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_Scalar_4, i64 0, i64 0), i64 63)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_5, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_5.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_4.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Scalar_6, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_6.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Scalar_7, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_7.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v74)
  call void @t2_drop(%Slot %v70)
  %v77 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v77)
  %v79 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v77)
  call void @t2_drop(%Slot %v75)
  call void @t2_drop(%Slot %v77)
  %v82 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_8, i64 0, i64 0), i64 2)
  %v83 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_8.box to i64))
  %v84 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v83)
  call void @t2_drop(%Slot %v79)
  %v86 = call %Str @t2_slot_ustr_own(%Slot %v84)
  call void @t2_drop(%Slot %v84)
  %v88 = call %Str @t2_str(i8* getelementptr ([38 x i8], [38 x i8]* @si_Chalk_Impl_Scalar_9, i64 0, i64 0), i64 37)
  %v89 = call %Str @t2_die_msg(%Str %v86, %Str %v88)
  call void @t2_drop_str(%Str %v86)
  call void @t2_die_unwind(%Str %v89)
  %v92 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v92)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v92
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v98 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v98)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v98
}

define internal %Slot @fi_Chalk_Impl_Scalar_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_Scalar_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::MOP::Class
@si_Chalk_MOP_Class_1 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::_refuse\00"
@si_Chalk_MOP_Class_2 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_MOP_Class_2.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_2, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_MOP_Class_3 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_MOP_Class_3.box = private constant %Str { i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_MOP_Class_3, i64 0, i64 0), i64 1, i8 0 }
@si_Chalk_MOP_Class_4 = private unnamed_addr constant [11 x i8] c"the stash \00"
@si_Chalk_MOP_Class_4.box = private constant %Str { i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_4, i64 0, i64 0), i64 10, i8 0 }
@si_Chalk_MOP_Class_5 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::$name\00"
@si_Chalk_MOP_Class_6 = private unnamed_addr constant [63 x i8] c":: emptied or assigned whole (a change to the MOP at run time)\00"
@si_Chalk_MOP_Class_6.box = private constant %Str { i8* getelementptr ([63 x i8], [63 x i8]* @si_Chalk_MOP_Class_6, i64 0, i64 0), i64 62, i8 0 }
@si_Chalk_MOP_Class_7 = private unnamed_addr constant [26 x i8] c"Chalk::MOP::Class::DELETE\00"
@si_Chalk_MOP_Class_8 = private unnamed_addr constant [25 x i8] c"a delete from the stash \00"
@si_Chalk_MOP_Class_8.box = private constant %Str { i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_8, i64 0, i64 0), i64 24, i8 0 }
@si_Chalk_MOP_Class_9 = private unnamed_addr constant [37 x i8] c":: (a change to the MOP at run time)\00"
@si_Chalk_MOP_Class_9.box = private constant %Str { i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 36, i8 0 }
@si_Chalk_MOP_Class_10 = private unnamed_addr constant [26 x i8] c"Chalk::MOP::Class::EXISTS\00"
@si_Chalk_MOP_Class_11 = private unnamed_addr constant [30 x i8] c"Chalk::MOP::Class::has_symbol\00"
@si_Chalk_MOP_Class_12 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::$symbols\00"
@si_Chalk_MOP_Class_13 = private unnamed_addr constant [36 x i8] c"Chalk::MOP::Class::$symbols_unknown\00"
@si_Chalk_MOP_Class_14 = private unnamed_addr constant [9 x i8] c"whether \00"
@si_Chalk_MOP_Class_14.box = private constant %Str { i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_14, i64 0, i64 0), i64 8, i8 0 }
@si_Chalk_MOP_Class_15 = private unnamed_addr constant [10 x i8] c":: holds \00"
@si_Chalk_MOP_Class_15.box = private constant %Str { i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_15, i64 0, i64 0), i64 9, i8 0 }
@si_Chalk_MOP_Class_16 = private unnamed_addr constant [82 x i8] c" (its presence is not known: the toolchain made it, or no symbol table was given)\00"
@si_Chalk_MOP_Class_16.box = private constant %Str { i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_16, i64 0, i64 0), i64 81, i8 0 }
@si_Chalk_MOP_Class_17 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::FETCH\00"
@si_Chalk_MOP_Class_18 = private unnamed_addr constant [23 x i8] c"the keys of the stash \00"
@si_Chalk_MOP_Class_18.box = private constant %Str { i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 22, i8 0 }
@si_Chalk_MOP_Class_19 = private unnamed_addr constant [46 x i8] c":: (perl's own names in it are not all known)\00"
@si_Chalk_MOP_Class_19.box = private constant %Str { i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 45, i8 0 }
@si_Chalk_MOP_Class_20 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::NEXTKEY\00"
@si_Chalk_MOP_Class_21 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::STORE\00"
@si_Chalk_MOP_Class_22 = private unnamed_addr constant [24 x i8] c"a store into the stash \00"
@si_Chalk_MOP_Class_22.box = private constant %Str { i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_22, i64 0, i64 0), i64 23, i8 0 }
@si_Chalk_MOP_Class_23 = private unnamed_addr constant [35 x i8] c"Chalk::MOP::Class::declare_symbols\00"
@si_Chalk_MOP_Class_24 = private unnamed_addr constant [36 x i8] c"Chalk::MOP::Class::_assert_unsealed\00"
@si_Chalk_MOP_Class_25 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::$sealed\00"
@si_Chalk_MOP_Class_26 = private unnamed_addr constant [20 x i8] c"Chalk::MOP::Class: \00"
@si_Chalk_MOP_Class_26.box = private constant %Str { i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_MOP_Class_26, i64 0, i64 0), i64 19, i8 0 }
@si_Chalk_MOP_Class_27 = private unnamed_addr constant [19 x i8] c" on sealed class '\00"
@si_Chalk_MOP_Class_27.box = private constant %Str { i8* getelementptr ([19 x i8], [19 x i8]* @si_Chalk_MOP_Class_27, i64 0, i64 0), i64 18, i8 0 }
@si_Chalk_MOP_Class_28 = private unnamed_addr constant [6 x i8] c"' -- \00"
@si_Chalk_MOP_Class_28.box = private constant %Str { i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_28, i64 0, i64 0), i64 5, i8 0 }
@si_Chalk_MOP_Class_29 = private unnamed_addr constant [29 x i8] c"construction ended at seal()\00"
@si_Chalk_MOP_Class_29.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_29, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_MOP_Class_30 = private unnamed_addr constant [37 x i8] c" at lib/Chalk/MOP/Class.pm line 42.\0A\00"
@si_Chalk_MOP_Class_31 = private unnamed_addr constant [16 x i8] c"declare_symbols\00"
@si_Chalk_MOP_Class_31.box = private constant %Str { i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_MOP_Class_31, i64 0, i64 0), i64 15, i8 0 }
@si_Chalk_MOP_Class_32 = private unnamed_addr constant [18 x i8] c"Chalk::MOP::Class\00"
@si_Chalk_MOP_Class_33 = private unnamed_addr constant [5 x i8] c"name\00"
@si_Chalk_MOP_Class_34 = private unnamed_addr constant [77 x i8] c"Required parameter 'name' is missing for \22Chalk::MOP::Class\22 constructor at \00"
@si_Chalk_MOP_Class_34.box = private constant %Str { i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_MOP_Class_34, i64 0, i64 0), i64 76, i8 0 }
@si_Chalk_MOP_Class_35 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_MOP_Class_35.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_MOP_Class_36 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_MOP_Class_36.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_MOP_Class_37 = private unnamed_addr constant [45 x i8] c" at Chalk::MOP::Class::__INITFIELDS line 3.\0A\00"
@si_Chalk_MOP_Class_38 = private unnamed_addr constant [11 x i8] c"superclass\00"
@si_Chalk_MOP_Class_39 = private unnamed_addr constant [31 x i8] c"Chalk::MOP::Class::$superclass\00"
@si_Chalk_MOP_Class_40 = private unnamed_addr constant [12 x i8] c"parent_name\00"
@si_Chalk_MOP_Class_41 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$parent_name\00"
@si_Chalk_MOP_Class_42 = private unnamed_addr constant [4 x i8] c"mop\00"
@si_Chalk_MOP_Class_43 = private unnamed_addr constant [76 x i8] c"Required parameter 'mop' is missing for \22Chalk::MOP::Class\22 constructor at \00"
@si_Chalk_MOP_Class_43.box = private constant %Str { i8* getelementptr ([76 x i8], [76 x i8]* @si_Chalk_MOP_Class_43, i64 0, i64 0), i64 75, i8 0 }
@si_Chalk_MOP_Class_44 = private unnamed_addr constant [45 x i8] c" at Chalk::MOP::Class::__INITFIELDS line 7.\0A\00"
@si_Chalk_MOP_Class_45 = private unnamed_addr constant [24 x i8] c"Chalk::MOP::Class::$mop\00"
@si_Chalk_MOP_Class_46 = private unnamed_addr constant [9 x i8] c"is_class\00"
@si_Chalk_MOP_Class_47 = private unnamed_addr constant [29 x i8] c"Chalk::MOP::Class::$is_class\00"
@si_Chalk_MOP_Class_48 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::@fields\00"
@si_Chalk_MOP_Class_49 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::@methods\00"
@si_Chalk_MOP_Class_50 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::@subs\00"
@si_Chalk_MOP_Class_51 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::@imports\00"
@si_Chalk_MOP_Class_52 = private unnamed_addr constant [34 x i8] c"Chalk::MOP::Class::@adjust_blocks\00"
@si_Chalk_MOP_Class_53 = private unnamed_addr constant [37 x i8] c"Chalk::MOP::Class::@class_scope_vars\00"
@si_Chalk_MOP_Class_54 = private unnamed_addr constant [31 x i8] c"Chalk::MOP::Class::@statements\00"
@si_Chalk_MOP_Class_55 = private unnamed_addr constant [34 x i8] c"Chalk::MOP::Class::@use_constants\00"
@si_Chalk_MOP_Class_56 = private unnamed_addr constant [29 x i8] c"Chalk::MOP::Class::@unloaded\00"
@si_Chalk_MOP_Class_57 = private unnamed_addr constant [30 x i8] c"Chalk::MOP::Class::%overloads\00"
@si_Chalk_MOP_Class_58 = private unnamed_addr constant [38 x i8] c"Chalk::MOP::Class::$overload_fallback\00"
@si_Chalk_MOP_Class_59 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$constructor\00"
@si_Chalk_MOP_Class_60 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$field_setup\00"
@si_Chalk_MOP_Class_61 = private unnamed_addr constant [62 x i8] c"Unrecognized parameters for \22Chalk::MOP::Class\22 constructor: \00"
@si_Chalk_MOP_Class_61.box = private constant %Str { i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_MOP_Class_61, i64 0, i64 0), i64 61, i8 0 }
@si_Chalk_MOP_Class_62 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_MOP_Class_62.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_62, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_MOP_Class_63 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_MOP_Class_63.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_63, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_MOP_Class_64 = private unnamed_addr constant [36 x i8] c" at Chalk::MOP::Class::new line 6.\0A\00"
define internal %Slot @fi_Chalk_MOP_Class_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_4, i64 0, i64 0), i64 10)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_4.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_str(i8* getelementptr ([63 x i8], [63 x i8]* @si_Chalk_MOP_Class_6, i64 0, i64 0), i64 62)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_6.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = load i1, i1* @t2_dying
  br i1 %v15, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v13)
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v17)
  ret %Slot %v17
cont2:
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_MOP_Class_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class_CLEAR(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_8, i64 0, i64 0), i64 24)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_8.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 36)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_9.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = load i1, i1* @t2_dying
  br i1 %v15, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v13)
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v17)
  ret %Slot %v17
cont2:
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_MOP_Class_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_DELETE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  %v6 = call %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v8 = load i1, i1* @t2_dying
  br i1 %v8, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v6)
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v10)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v10
cont2:
  %v13 = call i1 @t2_defined(%Slot %v6)
  br i1 %v13, label %then3, label %else4
then3:
  %v14 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v14, %Slot %v6)
  %v16 = call %Slot @t2_aref(%Array* %v14)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop_array(%Array* %v14)
  %v19 = select i1 %v1, %Slot %v16, %Slot %v6
  call void @t2_dup(%Slot %v19)
  call void @t2_drop(%Slot %v16)
  call void @t2_drop(%Slot %v6)
  br label %join7
else4:
  call void @t2_drop(%Slot %v6)
  %v24 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_14, i64 0, i64 0), i64 8)
  %v25 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v26 = call %Slot @t2_hget(%Slot %a0, %Str %v25)
  call void @t2_dup(%Slot %v26)
  %v28 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_14.box to i64))
  %v29 = call %Slot @t2_concat_s(%Slot %v28, %Slot %v26)
  call void @t2_drop(%Slot %v26)
  %v31 = call %Str @t2_str(i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_15, i64 0, i64 0), i64 9)
  %v32 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_15.box to i64))
  %v33 = call %Slot @t2_concat_s(%Slot %v29, %Slot %v32)
  call void @t2_drop(%Slot %v29)
  %v35 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v35)
  %v37 = call %Slot @t2_concat_s(%Slot %v33, %Slot %v35)
  call void @t2_drop(%Slot %v33)
  call void @t2_drop(%Slot %v35)
  %v40 = call %Str @t2_str(i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_16, i64 0, i64 0), i64 81)
  %v41 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_16.box to i64))
  %v42 = call %Slot @t2_concat_s(%Slot %v37, %Slot %v41)
  call void @t2_drop(%Slot %v37)
  %v44 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v42)
  call void @t2_drop(%Slot %v42)
  %v46 = load i1, i1* @t2_dying
  br i1 %v46, label %unwind5, label %cont6
unwind5:
  call void @t2_drop(%Slot %v44)
  %v48 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v48)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v48
cont6:
  %v51 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v51, %Slot %v44)
  %v53 = call %Slot @t2_aref(%Array* %v51)
  call void @t2_dup(%Slot %v53)
  call void @t2_drop_array(%Array* %v51)
  %v56 = select i1 %v1, %Slot %v53, %Slot %v44
  call void @t2_dup(%Slot %v56)
  call void @t2_drop(%Slot %v53)
  call void @t2_drop(%Slot %v44)
  br label %join7
join7:
  %v60 = phi %Slot [ %v19, %then3 ], [ %v56, %cont6 ]
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v60
}

define internal %Slot @fi_Chalk_MOP_Class_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_MOP_Class_10, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_EXISTS(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  %v6 = call %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v8 = load i1, i1* @t2_dying
  br i1 %v8, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v6)
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v10)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v10
cont2:
  %v13 = call i1 @t2_defined(%Slot %v6)
  br i1 %v13, label %then3, label %else7
then3:
  %v14 = call i1 @t2_truth_slot(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  br i1 %v14, label %then4, label %else5
then4:
  %v16 = add i64 0, 1
  %v17 = call %Slot @t2_box_i64(i64 %v16)
  br label %join6
else5:
  %v18 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join6
join6:
  %v19 = phi %Slot [ %v17, %then4 ], [ %v18, %else5 ]
  %v20 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v20, %Slot %v19)
  %v22 = call %Slot @t2_aref(%Array* %v20)
  call void @t2_dup(%Slot %v22)
  call void @t2_drop_array(%Array* %v20)
  %v25 = select i1 %v1, %Slot %v22, %Slot %v19
  call void @t2_dup(%Slot %v25)
  call void @t2_drop(%Slot %v22)
  br label %join10
else7:
  call void @t2_drop(%Slot %v6)
  %v29 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_14, i64 0, i64 0), i64 8)
  %v30 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v31 = call %Slot @t2_hget(%Slot %a0, %Str %v30)
  call void @t2_dup(%Slot %v31)
  %v33 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_14.box to i64))
  %v34 = call %Slot @t2_concat_s(%Slot %v33, %Slot %v31)
  call void @t2_drop(%Slot %v31)
  %v36 = call %Str @t2_str(i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_15, i64 0, i64 0), i64 9)
  %v37 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_15.box to i64))
  %v38 = call %Slot @t2_concat_s(%Slot %v34, %Slot %v37)
  call void @t2_drop(%Slot %v34)
  %v40 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v40)
  %v42 = call %Slot @t2_concat_s(%Slot %v38, %Slot %v40)
  call void @t2_drop(%Slot %v38)
  call void @t2_drop(%Slot %v40)
  %v45 = call %Str @t2_str(i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_16, i64 0, i64 0), i64 81)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_16.box to i64))
  %v47 = call %Slot @t2_concat_s(%Slot %v42, %Slot %v46)
  call void @t2_drop(%Slot %v42)
  %v49 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = load i1, i1* @t2_dying
  br i1 %v51, label %unwind8, label %cont9
unwind8:
  call void @t2_drop(%Slot %v49)
  %v53 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v53)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v53
cont9:
  %v56 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v56, %Slot %v49)
  %v58 = call %Slot @t2_aref(%Array* %v56)
  call void @t2_dup(%Slot %v58)
  call void @t2_drop_array(%Array* %v56)
  %v61 = select i1 %v1, %Slot %v58, %Slot %v49
  call void @t2_dup(%Slot %v61)
  call void @t2_drop(%Slot %v58)
  call void @t2_drop(%Slot %v49)
  br label %join10
join10:
  %v65 = phi %Slot [ %v25, %join6 ], [ %v61, %cont9 ]
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v65
}

define internal %Slot @fi_Chalk_MOP_Class_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_17, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 22)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_18.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_str(i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 45)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_19.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = load i1, i1* @t2_dying
  br i1 %v15, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v13)
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v17)
  ret %Slot %v17
cont2:
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_MOP_Class_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class_FIRSTKEY(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 22)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_18.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_str(i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 45)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_19.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = load i1, i1* @t2_dying
  br i1 %v15, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v13)
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v17)
  ret %Slot %v17
cont2:
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_MOP_Class_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_20, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_NEXTKEY(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_22, i64 0, i64 0), i64 23)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_22.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 36)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_9.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = load i1, i1* @t2_dying
  br i1 %v15, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v13)
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v17)
  ret %Slot %v17
cont2:
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_MOP_Class_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_21, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_MOP_Class_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_1(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_13(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_13_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_13(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_16(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_16_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_16(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_17(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_17_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_17(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_18(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_18_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_18(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_2(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_2_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_2(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_20(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_hnew()
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_20_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_20(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_4(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_4_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_4(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___INITFIELDS(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = add i64 0, 3
  %v4 = call %Slot @t2_aget(%Array* %a0, i64 %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = add i64 0, 2
  %v7 = call %Slot @t2_aget(%Array* %a0, i64 %v6)
  call void @t2_dup(%Slot %v7)
  %v9 = add i64 0, 1
  %v10 = call %Slot @t2_aget(%Array* %a0, i64 %v9)
  call void @t2_dup(%Slot %v10)
  %v12 = call %Array* @t2_new_array()
  %v13 = add i64 0, 0
  %v14 = call %Slot @t2_aget(%Array* %a0, i64 %v13)
  call void @t2_dup(%Slot %v14)
  call void @t2_apush(%Array* %v12, %Slot %v14)
  call void @t2_drop(%Slot %v14)
  call void @t2_apush(%Array* %v12, %Slot %v10)
  call void @t2_apush(%Array* %v12, %Slot %v7)
  call void @t2_apush(%Array* %v12, %Slot %v4)
  %v21 = add i64 0, 0
  %v22 = call %Slot @t2_aget(%Array* %v12, i64 %v21)
  call void @t2_dup(%Slot %v22)
  call void @t2_cell_set(%Slot* %v0, %Slot %v22)
  call void @t2_drop(%Slot %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v12, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v12, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop(%Slot %v31)
  %v34 = add i64 0, 3
  %v35 = call %Slot @t2_aget(%Array* %v12, i64 %v34)
  call void @t2_dup(%Slot %v35)
  call void @t2_drop_array(%Array* %v12)
  call void @t2_drop(%Slot %v35)
  %v39 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_33, i64 0, i64 0), i64 4)
  %v40 = call i1 @t2_hexists(%Slot %v10, %Str %v39)
  br i1 %v40, label %then1, label %else2
then1:
  br label %join4
else2:
  call void @t2_drop(%Slot %v10)
  %v42 = call %Str @t2_str(i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_MOP_Class_34, i64 0, i64 0), i64 76)
  %v43 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_34.box to i64))
  %v44 = call %Slot @t2_concat_s(%Slot %v43, %Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v46 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 6)
  %v47 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_35.box to i64))
  %v48 = call %Slot @t2_concat_s(%Slot %v44, %Slot %v47)
  call void @t2_drop(%Slot %v44)
  %v50 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v4)
  call void @t2_drop(%Slot %v48)
  call void @t2_drop(%Slot %v4)
  %v53 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 2)
  %v54 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_36.box to i64))
  %v55 = call %Slot @t2_concat_s(%Slot %v50, %Slot %v54)
  call void @t2_drop(%Slot %v50)
  %v57 = call %Str @t2_slot_ustr_own(%Slot %v55)
  call void @t2_drop(%Slot %v55)
  %v59 = call %Str @t2_str(i8* getelementptr ([45 x i8], [45 x i8]* @si_Chalk_MOP_Class_37, i64 0, i64 0), i64 44)
  %v60 = call %Str @t2_die_msg(%Str %v57, %Str %v59)
  call void @t2_drop_str(%Str %v57)
  call void @t2_die_unwind(%Str %v60)
  %v63 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v63)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v63
dead3:
  unreachable
join4:
  %v66 = call %Slot @t2_hdelete(%Slot %v10, %Str %v39)
  %v67 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v67)
  %v69 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v67, %Str %v69, %Slot %v66)
  call void @t2_drop(%Slot %v66)
  %v72 = call %Str @t2_str(i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_38, i64 0, i64 0), i64 10)
  %v73 = call i1 @t2_hexists(%Slot %v10, %Str %v72)
  br i1 %v73, label %then5, label %else6
then5:
  %v74 = call %Slot @t2_hdelete(%Slot %v10, %Str %v72)
  br label %join9
else6:
  %v75 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v75)
  %v77 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_1(%Slot %v75)
  call void @t2_drop(%Slot %v75)
  %v79 = load i1, i1* @t2_dying
  br i1 %v79, label %unwind7, label %cont8
unwind7:
  call void @t2_drop(%Slot %v4)
  call void @t2_drop(%Slot %v7)
  call void @t2_drop(%Slot %v10)
  call void @t2_drop(%Slot %v67)
  call void @t2_drop(%Slot %v77)
  %v85 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v85)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v85
cont8:
  br label %join9
join9:
  %v88 = phi %Slot [ %v74, %then5 ], [ %v77, %cont8 ]
  %v89 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_MOP_Class_39, i64 0, i64 0), i64 30)
  call void @t2_hset(%Slot %v67, %Str %v89, %Slot %v88)
  call void @t2_drop(%Slot %v88)
  %v92 = call %Str @t2_str(i8* getelementptr ([12 x i8], [12 x i8]* @si_Chalk_MOP_Class_40, i64 0, i64 0), i64 11)
  %v93 = call i1 @t2_hexists(%Slot %v10, %Str %v92)
  br i1 %v93, label %then10, label %else11
then10:
  %v94 = call %Slot @t2_hdelete(%Slot %v10, %Str %v92)
  br label %join14
else11:
  %v95 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v95)
  %v97 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_2(%Slot %v95)
  call void @t2_drop(%Slot %v95)
  %v99 = load i1, i1* @t2_dying
  br i1 %v99, label %unwind12, label %cont13
unwind12:
  call void @t2_drop(%Slot %v4)
  call void @t2_drop(%Slot %v7)
  call void @t2_drop(%Slot %v10)
  call void @t2_drop(%Slot %v67)
  call void @t2_drop(%Slot %v97)
  %v105 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v105)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v105
cont13:
  br label %join14
join14:
  %v108 = phi %Slot [ %v94, %then10 ], [ %v97, %cont13 ]
  %v109 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_41, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v67, %Str %v109, %Slot %v108)
  call void @t2_drop(%Slot %v108)
  %v112 = call %Str @t2_str(i8* getelementptr ([4 x i8], [4 x i8]* @si_Chalk_MOP_Class_42, i64 0, i64 0), i64 3)
  %v113 = call i1 @t2_hexists(%Slot %v10, %Str %v112)
  br i1 %v113, label %then15, label %else16
then15:
  call void @t2_drop(%Slot %v4)
  call void @t2_drop(%Slot %v7)
  br label %join18
else16:
  call void @t2_drop(%Slot %v10)
  call void @t2_drop(%Slot %v67)
  %v118 = call %Str @t2_str(i8* getelementptr ([76 x i8], [76 x i8]* @si_Chalk_MOP_Class_43, i64 0, i64 0), i64 75)
  %v119 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_43.box to i64))
  %v120 = call %Slot @t2_concat_s(%Slot %v119, %Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v122 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 6)
  %v123 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_35.box to i64))
  %v124 = call %Slot @t2_concat_s(%Slot %v120, %Slot %v123)
  call void @t2_drop(%Slot %v120)
  %v126 = call %Slot @t2_concat_s(%Slot %v124, %Slot %v4)
  call void @t2_drop(%Slot %v124)
  call void @t2_drop(%Slot %v4)
  %v129 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 2)
  %v130 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_36.box to i64))
  %v131 = call %Slot @t2_concat_s(%Slot %v126, %Slot %v130)
  call void @t2_drop(%Slot %v126)
  %v133 = call %Str @t2_slot_ustr_own(%Slot %v131)
  call void @t2_drop(%Slot %v131)
  %v135 = call %Str @t2_str(i8* getelementptr ([45 x i8], [45 x i8]* @si_Chalk_MOP_Class_44, i64 0, i64 0), i64 44)
  %v136 = call %Str @t2_die_msg(%Str %v133, %Str %v135)
  call void @t2_drop_str(%Str %v133)
  call void @t2_die_unwind(%Str %v136)
  %v139 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v139)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v139
dead17:
  unreachable
join18:
  %v142 = call %Slot @t2_hdelete(%Slot %v10, %Str %v112)
  %v143 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_45, i64 0, i64 0), i64 23)
  call void @t2_hset(%Slot %v67, %Str %v143, %Slot %v142)
  call void @t2_drop(%Slot %v142)
  %v146 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_46, i64 0, i64 0), i64 8)
  %v147 = call i1 @t2_hexists(%Slot %v10, %Str %v146)
  br i1 %v147, label %then19, label %else20
then19:
  %v148 = call %Slot @t2_hdelete(%Slot %v10, %Str %v146)
  call void @t2_drop(%Slot %v10)
  br label %join23
else20:
  call void @t2_drop(%Slot %v10)
  %v151 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v151)
  %v153 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_4(%Slot %v151)
  call void @t2_drop(%Slot %v151)
  %v155 = load i1, i1* @t2_dying
  br i1 %v155, label %unwind21, label %cont22
unwind21:
  call void @t2_drop(%Slot %v67)
  call void @t2_drop(%Slot %v153)
  %v158 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v158)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v158
cont22:
  br label %join23
join23:
  %v161 = phi %Slot [ %v148, %then19 ], [ %v153, %cont22 ]
  %v162 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_47, i64 0, i64 0), i64 28)
  call void @t2_hset(%Slot %v67, %Str %v162, %Slot %v161)
  call void @t2_drop(%Slot %v161)
  %v165 = call %Array* @t2_new_array()
  %v166 = call %Slot @t2_aref(%Array* %v165)
  call void @t2_dup(%Slot %v166)
  call void @t2_drop_array(%Array* %v165)
  %v169 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_48, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v67, %Str %v169, %Slot %v166)
  call void @t2_drop(%Slot %v166)
  %v172 = call %Array* @t2_new_array()
  %v173 = call %Slot @t2_aref(%Array* %v172)
  call void @t2_dup(%Slot %v173)
  call void @t2_drop_array(%Array* %v172)
  %v176 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_49, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v67, %Str %v176, %Slot %v173)
  call void @t2_drop(%Slot %v173)
  %v179 = call %Array* @t2_new_array()
  %v180 = call %Slot @t2_aref(%Array* %v179)
  call void @t2_dup(%Slot %v180)
  call void @t2_drop_array(%Array* %v179)
  %v183 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_50, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v67, %Str %v183, %Slot %v180)
  call void @t2_drop(%Slot %v180)
  %v186 = call %Array* @t2_new_array()
  %v187 = call %Slot @t2_aref(%Array* %v186)
  call void @t2_dup(%Slot %v187)
  call void @t2_drop_array(%Array* %v186)
  %v190 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_51, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v67, %Str %v190, %Slot %v187)
  call void @t2_drop(%Slot %v187)
  %v193 = call %Array* @t2_new_array()
  %v194 = call %Slot @t2_aref(%Array* %v193)
  call void @t2_dup(%Slot %v194)
  call void @t2_drop_array(%Array* %v193)
  %v197 = call %Str @t2_str(i8* getelementptr ([34 x i8], [34 x i8]* @si_Chalk_MOP_Class_52, i64 0, i64 0), i64 33)
  call void @t2_hset(%Slot %v67, %Str %v197, %Slot %v194)
  call void @t2_drop(%Slot %v194)
  %v200 = call %Array* @t2_new_array()
  %v201 = call %Slot @t2_aref(%Array* %v200)
  call void @t2_dup(%Slot %v201)
  call void @t2_drop_array(%Array* %v200)
  %v204 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_53, i64 0, i64 0), i64 36)
  call void @t2_hset(%Slot %v67, %Str %v204, %Slot %v201)
  call void @t2_drop(%Slot %v201)
  %v207 = call %Array* @t2_new_array()
  %v208 = call %Slot @t2_aref(%Array* %v207)
  call void @t2_dup(%Slot %v208)
  call void @t2_drop_array(%Array* %v207)
  %v211 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_MOP_Class_54, i64 0, i64 0), i64 30)
  call void @t2_hset(%Slot %v67, %Str %v211, %Slot %v208)
  call void @t2_drop(%Slot %v208)
  %v214 = call %Array* @t2_new_array()
  %v215 = call %Slot @t2_aref(%Array* %v214)
  call void @t2_dup(%Slot %v215)
  call void @t2_drop_array(%Array* %v214)
  %v218 = call %Str @t2_str(i8* getelementptr ([34 x i8], [34 x i8]* @si_Chalk_MOP_Class_55, i64 0, i64 0), i64 33)
  call void @t2_hset(%Slot %v67, %Str %v218, %Slot %v215)
  call void @t2_drop(%Slot %v215)
  %v221 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v221)
  %v223 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_13(%Slot %v221)
  call void @t2_drop(%Slot %v221)
  %v225 = load i1, i1* @t2_dying
  br i1 %v225, label %unwind24, label %cont25
unwind24:
  call void @t2_drop(%Slot %v67)
  call void @t2_drop(%Slot %v223)
  %v228 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v228)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v228
cont25:
  %v231 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_25, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v67, %Str %v231, %Slot %v223)
  call void @t2_drop(%Slot %v223)
  %v234 = call %Array* @t2_new_array()
  %v235 = call %Slot @t2_aref(%Array* %v234)
  call void @t2_dup(%Slot %v235)
  call void @t2_drop_array(%Array* %v234)
  %v238 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_56, i64 0, i64 0), i64 28)
  call void @t2_hset(%Slot %v67, %Str %v238, %Slot %v235)
  call void @t2_drop(%Slot %v235)
  %v241 = call %Slot @t2_hnew()
  %v242 = call %Str @t2_str(i8* getelementptr ([30 x i8], [30 x i8]* @si_Chalk_MOP_Class_57, i64 0, i64 0), i64 29)
  call void @t2_hset(%Slot %v67, %Str %v242, %Slot %v241)
  call void @t2_drop(%Slot %v241)
  %v245 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v245)
  %v247 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_16(%Slot %v245)
  call void @t2_drop(%Slot %v245)
  %v249 = load i1, i1* @t2_dying
  br i1 %v249, label %unwind26, label %cont27
unwind26:
  call void @t2_drop(%Slot %v67)
  call void @t2_drop(%Slot %v247)
  %v252 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v252)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v252
cont27:
  %v255 = call %Str @t2_str(i8* getelementptr ([38 x i8], [38 x i8]* @si_Chalk_MOP_Class_58, i64 0, i64 0), i64 37)
  call void @t2_hset(%Slot %v67, %Str %v255, %Slot %v247)
  call void @t2_drop(%Slot %v247)
  %v258 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v258)
  %v260 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_17(%Slot %v258)
  call void @t2_drop(%Slot %v258)
  %v262 = load i1, i1* @t2_dying
  br i1 %v262, label %unwind28, label %cont29
unwind28:
  call void @t2_drop(%Slot %v67)
  call void @t2_drop(%Slot %v260)
  %v265 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v265)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v265
cont29:
  %v268 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_59, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v67, %Str %v268, %Slot %v260)
  call void @t2_drop(%Slot %v260)
  %v271 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v271)
  %v273 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_18(%Slot %v271)
  call void @t2_drop(%Slot %v271)
  %v275 = load i1, i1* @t2_dying
  br i1 %v275, label %unwind30, label %cont31
unwind30:
  call void @t2_drop(%Slot %v67)
  call void @t2_drop(%Slot %v273)
  %v278 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v278)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v278
cont31:
  %v281 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_60, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v67, %Str %v281, %Slot %v273)
  call void @t2_drop(%Slot %v273)
  %v284 = call %Slot @t2_slot(i8 0, i64 0)
  %v285 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v67, %Str %v285, %Slot %v284)
  %v287 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v287)
  %v289 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_20(%Slot %v287)
  call void @t2_drop(%Slot %v287)
  %v291 = load i1, i1* @t2_dying
  br i1 %v291, label %unwind32, label %cont33
unwind32:
  call void @t2_drop(%Slot %v67)
  call void @t2_drop(%Slot %v289)
  %v294 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v294)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v294
cont33:
  %v297 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_13, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %v67, %Str %v297, %Slot %v289)
  call void @t2_drop(%Slot %v67)
  call void @t2_drop(%Slot %v289)
  %v301 = call %Array* @t2_new_array()
  %v302 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v301, %Array* %v302)
  call void @t2_drop_array(%Array* %v302)
  %v305 = call %Slot @t2_aref(%Array* %v301)
  call void @t2_dup(%Slot %v305)
  call void @t2_drop_array(%Array* %v301)
  %v308 = select i1 %v1, %Slot %v305, %Slot %v284
  call void @t2_dup(%Slot %v308)
  call void @t2_drop(%Slot %v305)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v308
}

define internal %Slot @fi_Chalk_MOP_Class___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_MOP_Class___INITFIELDS(%Array* %args)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_25, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call i1 @t2_truth_slot(%Slot %v3)
  call void @t2_drop(%Slot %v3)
  br i1 %v5, label %then1, label %else3
then1:
  %v7 = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_MOP_Class_26, i64 0, i64 0), i64 19)
  %v8 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_26.box to i64))
  %v9 = call %Slot @t2_concat_s(%Slot %v8, %Slot %a1)
  %v10 = call %Str @t2_str(i8* getelementptr ([19 x i8], [19 x i8]* @si_Chalk_MOP_Class_27, i64 0, i64 0), i64 18)
  %v11 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_27.box to i64))
  %v12 = call %Slot @t2_concat_s(%Slot %v9, %Slot %v11)
  call void @t2_drop(%Slot %v9)
  %v14 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v15 = call %Slot @t2_hget(%Slot %a0, %Str %v14)
  call void @t2_dup(%Slot %v15)
  %v17 = call %Slot @t2_concat_s(%Slot %v12, %Slot %v15)
  call void @t2_drop(%Slot %v12)
  call void @t2_drop(%Slot %v15)
  %v20 = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_28, i64 0, i64 0), i64 5)
  %v21 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_28.box to i64))
  %v22 = call %Slot @t2_concat_s(%Slot %v17, %Slot %v21)
  call void @t2_drop(%Slot %v17)
  %v24 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_29, i64 0, i64 0), i64 28)
  %v25 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_29.box to i64))
  %v26 = call %Slot @t2_concat_s(%Slot %v22, %Slot %v25)
  call void @t2_drop(%Slot %v22)
  %v28 = call %Str @t2_slot_ustr_own(%Slot %v26)
  call void @t2_drop(%Slot %v26)
  %v30 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_30, i64 0, i64 0), i64 36)
  %v31 = call %Str @t2_die_msg(%Str %v28, %Str %v30)
  call void @t2_drop_str(%Str %v28)
  call void @t2_die_unwind(%Str %v31)
  %v34 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v34)
  ret %Slot %v34
dead2:
  unreachable
else3:
  br label %join4
join4:
  %v36 = call %Array* @t2_new_array()
  %v37 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v36, %Array* %v37)
  call void @t2_drop_array(%Array* %v37)
  %v40 = call %Slot @t2_aref(%Array* %v36)
  call void @t2_dup(%Slot %v40)
  call void @t2_drop_array(%Array* %v36)
  %v43 = call %Slot @t2_slot(i8 0, i64 0)
  %v44 = select i1 %v0, %Slot %v40, %Slot %v43
  call void @t2_dup(%Slot %v44)
  call void @t2_drop(%Slot %v40)
  ret %Slot %v44
}

define internal %Slot @fi_Chalk_MOP_Class__assert_unsealed_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_24, i64 0, i64 0), i64 35)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class__refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_2, i64 0, i64 0), i64 28)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_2.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a0)
  %v5 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_MOP_Class_3, i64 0, i64 0), i64 1)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_3.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_slot_str_own(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  call void @t2_eprint(%Str %v9)
  call void @t2_drop_str(%Str %v9)
  %v13 = add i64 0, 1
  %v14 = add i64 0, 255
  call void @t2_exit(i64 %v14)
  unreachable
dead1:
  unreachable
}

define internal %Slot @fi_Chalk_MOP_Class__refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_declare_symbols(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = call %Slot @t2_hnew()
  %v1 = call %Slot @t2_hnew()
  %v2 = load i1, i1* @t2_want
  %v3 = load i1, i1* @t2_void
  %v4 = call %Str @t2_str(i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_MOP_Class_31, i64 0, i64 0), i64 15)
  %v5 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_31.box to i64))
  %v6 = add i1 0, 0
  %v7 = add i1 0, 1
  store i1 %v6, i1* @t2_want
  store i1 %v7, i1* @t2_void
  %v9 = call %Slot @fi_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %v5)
  call void @t2_drop(%Slot %v9)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v0)
  call void @t2_drop(%Slot %v1)
  %v14 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v14)
  ret %Slot %v14
cont2:
  %v16 = call %Array* @t2_hpairs(%Slot %a1)
  call void @t2_drop_array(%Array* %v16)
  %v18 = call %Slot @t2_hderef_r(%Slot %a1)
  %v19 = call %Array* @t2_hkeys(%Slot %v18)
  call void @t2_drop(%Slot %v18)
  %v21 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v21, %Array* %v19)
  call void @t2_drop_array(%Array* %v19)
  %v24 = add i64 0, 0
  br label %loop3
loop3:
  %v25 = phi i64 [ %v24, %cont2 ], [ %v40, %body4 ]
  %v26 = call i64 @t2_alen(%Array* %v21)
  %v27 = icmp sgt i64 %v26, %v25
  br i1 %v27, label %body4, label %exit5
body4:
  %v28 = call %Slot @t2_aget(%Array* %v21, i64 %v25)
  call void @t2_dup(%Slot %v28)
  %v30 = call %Str @t2_slot_key(%Slot %v28)
  %v31 = call %Slot @t2_hget(%Slot %a1, %Str %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_str(%Str %v30)
  %v34 = call %Str @t2_slot_key(%Slot %v28)
  call void @t2_drop(%Slot %v28)
  call void @t2_hset(%Slot %v1, %Str %v34, %Slot %v31)
  call void @t2_drop_str(%Str %v34)
  call void @t2_drop(%Slot %v31)
  %v39 = add i64 0, 1
  %v40 = add i64 %v25, %v39
  br label %loop3
exit5:
  call void @t2_drop_array(%Array* %v21)
  %v42 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %a0, %Str %v42, %Slot %v1)
  call void @t2_drop(%Slot %v1)
  %v45 = call %Array* @t2_aderef(%Slot %a2)
  call void @t2_dup_array(%Array* %v45)
  br label %loop6
loop6:
  %v47 = phi i64 [ %v24, %exit5 ], [ %v58, %body7 ]
  %v48 = call i64 @t2_alen(%Array* %v45)
  %v49 = icmp sgt i64 %v48, %v47
  br i1 %v49, label %body7, label %exit8
body7:
  %v50 = add i64 0, 1
  %v51 = call %Slot @t2_box_i64(i64 %v50)
  %v52 = call %Slot @t2_aget(%Array* %v45, i64 %v47)
  call void @t2_dup(%Slot %v52)
  %v54 = call %Str @t2_slot_key(%Slot %v52)
  call void @t2_drop(%Slot %v52)
  call void @t2_hset(%Slot %v0, %Str %v54, %Slot %v51)
  call void @t2_drop_str(%Str %v54)
  %v58 = add i64 %v47, %v50
  br label %loop6
exit8:
  call void @t2_drop_array(%Array* %v45)
  %v60 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_13, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %a0, %Str %v60, %Slot %v0)
  call void @t2_drop(%Slot %v0)
  %v63 = call %Array* @t2_new_array()
  %v64 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v63, %Array* %v64)
  call void @t2_drop_array(%Array* %v64)
  %v67 = call %Slot @t2_aref(%Array* %v63)
  call void @t2_dup(%Slot %v67)
  call void @t2_drop_array(%Array* %v63)
  %v70 = call %Slot @t2_slot(i8 0, i64 0)
  %v71 = select i1 %v2, %Slot %v67, %Slot %v70
  call void @t2_dup(%Slot %v71)
  call void @t2_drop(%Slot %v67)
  ret %Slot %v71
}

define internal %Slot @fi_Chalk_MOP_Class_declare_symbols_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_MOP_Class_23, i64 0, i64 0), i64 34)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_MOP_Class_declare_symbols(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call i1 @t2_defined(%Slot %v3)
  call void @t2_drop(%Slot %v3)
  br i1 %v5, label %then1, label %else2
then1:
  %v7 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_13, i64 0, i64 0), i64 35)
  %v8 = call %Slot @t2_hget(%Slot %a0, %Str %v7)
  call void @t2_dup(%Slot %v8)
  %v10 = call %Str @t2_slot_key(%Slot %a1)
  %v11 = call %Slot @t2_hget(%Slot %v8, %Str %v10)
  call void @t2_dup(%Slot %v11)
  call void @t2_drop(%Slot %v8)
  call void @t2_drop_str(%Str %v10)
  %v15 = call i1 @t2_truth_slot(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v17 = add i1 0, 0
  %v18 = icmp eq i1 %v15, %v17
  br label %join3
else2:
  br label %join3
join3:
  %v19 = phi i1 [ %v5, %else2 ], [ %v18, %then1 ]
  %v20 = add i1 0, 0
  %v21 = icmp eq i1 %v19, %v20
  br i1 %v21, label %then4, label %else5
then4:
  %v22 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join9
else5:
  %v23 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 27)
  %v24 = call %Slot @t2_hget(%Slot %a0, %Str %v23)
  call void @t2_dup(%Slot %v24)
  %v26 = call %Str @t2_slot_key(%Slot %a1)
  %v27 = call i1 @t2_hexists(%Slot %v24, %Str %v26)
  call void @t2_drop(%Slot %v24)
  call void @t2_drop_str(%Str %v26)
  br i1 %v27, label %then6, label %else7
then6:
  %v30 = add i64 0, 1
  br label %join8
else7:
  %v31 = add i64 0, 0
  br label %join8
join8:
  %v32 = phi i64 [ %v30, %then6 ], [ %v31, %else7 ]
  %v33 = call %Slot @t2_box_i64(i64 %v32)
  br label %join9
join9:
  %v34 = phi %Slot [ %v22, %then4 ], [ %v33, %join8 ]
  call void @t2_dup(%Slot %v34)
  ret %Slot %v34
}

define internal %Slot @fi_Chalk_MOP_Class_has_symbol_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([30 x i8], [30 x i8]* @si_Chalk_MOP_Class_11, i64 0, i64 0), i64 29)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_32, i64 0, i64 0), i64 17)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = call %Array* @t2_new_args()
  %v38 = call %Slot @t2_sref(%Slot* %v2)
  call void @t2_dup(%Slot %v38)
  call void @t2_apush_alias(%Array* %v37, %Slot %v38)
  call void @t2_drop(%Slot %v38)
  %v42 = call %Slot @t2_fresh(%Slot %v11)
  call void @t2_apush_alias(%Array* %v37, %Slot %v42)
  call void @t2_drop(%Slot %v42)
  %v45 = call %Slot @t2_sref(%Slot* %v1)
  call void @t2_dup(%Slot %v45)
  call void @t2_apush_alias(%Array* %v37, %Slot %v45)
  call void @t2_drop(%Slot %v45)
  %v49 = call %Slot @t2_sref(%Slot* %v0)
  call void @t2_dup(%Slot %v49)
  call void @t2_apush_alias(%Array* %v37, %Slot %v49)
  call void @t2_drop(%Slot %v49)
  %v53 = add i1 0, 0
  %v54 = add i1 0, 1
  store i1 %v53, i1* @t2_want
  store i1 %v54, i1* @t2_void
  %v56 = call %Slot @fi_Chalk_MOP_Class___INITFIELDS(%Array* %v37)
  call void @t2_drop_array(%Array* %v37)
  call void @t2_drop(%Slot %v56)
  %v59 = load i1, i1* @t2_dying
  br i1 %v59, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v61 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v61)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v61
cont2:
  %v66 = call i64 @t2_hcount(%Slot %v11)
  %v67 = call i1 @t2_truth_i64(i64 %v66)
  br i1 %v67, label %then3, label %else5
then3:
  %v68 = call %Str @t2_str(i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_MOP_Class_61, i64 0, i64 0), i64 61)
  %v69 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v71 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_62, i64 0, i64 0), i64 2)
  %v72 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_62.box to i64))
  %v73 = call %Slot @t2_join_s(%Slot %v72, %Array* %v69)
  call void @t2_drop_array(%Array* %v69)
  %v75 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_61.box to i64))
  %v76 = call %Slot @t2_concat_s(%Slot %v75, %Slot %v73)
  call void @t2_drop(%Slot %v73)
  %v78 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_63, i64 0, i64 0), i64 4)
  %v79 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_63.box to i64))
  %v80 = call %Slot @t2_concat_s(%Slot %v76, %Slot %v79)
  call void @t2_drop(%Slot %v76)
  %v82 = load %Slot, %Slot* %v1
  call void @t2_dup(%Slot %v82)
  %v84 = call %Slot @t2_concat_s(%Slot %v80, %Slot %v82)
  call void @t2_drop(%Slot %v80)
  call void @t2_drop(%Slot %v82)
  %v87 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 6)
  %v88 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_35.box to i64))
  %v89 = call %Slot @t2_concat_s(%Slot %v84, %Slot %v88)
  call void @t2_drop(%Slot %v84)
  %v91 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v91)
  %v93 = call %Slot @t2_concat_s(%Slot %v89, %Slot %v91)
  call void @t2_drop(%Slot %v89)
  call void @t2_drop(%Slot %v91)
  %v96 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 2)
  %v97 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_36.box to i64))
  %v98 = call %Slot @t2_concat_s(%Slot %v93, %Slot %v97)
  call void @t2_drop(%Slot %v93)
  %v100 = call %Str @t2_slot_ustr_own(%Slot %v98)
  call void @t2_drop(%Slot %v98)
  %v102 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_64, i64 0, i64 0), i64 35)
  %v103 = call %Str @t2_die_msg(%Str %v100, %Str %v102)
  call void @t2_drop_str(%Str %v100)
  call void @t2_die_unwind(%Str %v103)
  %v106 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v106)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v106
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v112 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v112)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v112
}

define internal %Slot @fi_Chalk_MOP_Class_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_MOP_Class_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

