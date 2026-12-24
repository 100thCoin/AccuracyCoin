	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;              AccuracyCoin               ;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	
	; This ROM is a collection of accuracy tests on an NROM cartridge.
	; NOTE: While most of these tests are universal to all revisions of the NES board, CPU, and PPU, there are a handful of tests that are not going to pass on all revisions.
	; To be more specific, these tests were designed for an RP2A03G APU/CPU, and an RP2C02G PPU.
	; Additionally, if you run this ROM on your console with a flash cart, you might fail some tests. Notably, the open bus tests fail on an Everdrive N8 Pro.
	
	; If you are looking for a specific test, consider CRTL + F searching for "TestPages:", as that's where the list of tests is.
	; The format for the tests as they are stored in the ROM is:
	; table "Name of test", $FF, Address_To_Store_Test_Results, Address_To_Jump_To_In_Order_To_Run_The_Test
	; so to easily find the code for a test, you can search for the "Address_To_Jump_To_In_Order_To_Run_The_Test:" routine for a given test.
	
	; NOTE: The NMI and IRQ vectors both point to RAM. This allows me to create tests that have different NMI/IRQ routines.
	
	;;;; HEADER AND COMPILER STUFF ;;;;
	.inesprg 2  ; 2 banks
	.ineschr 1  ; 
	.inesmap 0  ; mapper 0 = NROM
	.inesmir 0  ; background mirroring, horizontal
	;;;; CONSTANTS ;;;;	

flag_c = $1
flag_z = $2
flag_i = $4
flag_d = $8
flag_v = $40
flag_n = $80	
	
byte0 = $0
byte1 = $1
byte2 = $2
byte3 = $3

suitePointer = $5
dontSetPointer = $7

byte8 = $8
byte9 = $9

byteF = $F
ErrorCode = $10
initialSubTest = $11
result_DMCDMASync_PreTest = $12
menuTabXPos = $14
menuCursorXPos = $15
menuCursorYPos = $16
menuHeight = $17
controller = $18
controller_New = $19
testAddressPointer = $1A

TestResultPointer = $1E

Test_UnOp_OperandTargetAddrLo = $20
Test_UnOp_OperandTargetAddrHi = $21
Test_UnOp_ValueAtAddressForTest = $22
Test_UnOp_A = $23
Test_UnOp_X = $24
Test_UnOp_Y = $25
Test_UnOp_FlagsInit = $26
Test_UnOp_SP = $27
Test_UnOp_ExpectedResultAddrLo = $28
Test_UnOp_ExpectedResultAddrHi = $29
Test_UnOp_ValueAtAddressResult = $2A
Test_UnOp_CMP = $2B
Test_UnOp_CPX = $2C
Test_UnOp_CPY = $2D
Test_UnOp_CM_Flags = $2E
Test_UnOp_CPS = $2F
Test_UnOp_IndirectPointerLo = $30
Test_UnOp_IndirectPointerHi = $31
Test_UnOp_CycleDelayPostDMA = $32

HighlightTextPrinted = $33
AutomateTestSuite = $34
RunningAllTests = $35
PostAllTestScreen = $36
PostAllTestTally = $37
PostAllPassTally = $38
PrintDecimalTensCheck = $39
result_VblankSync_PreTest = $3A
DebugMode = $3B
rtsOff = $3C
AllTestMenuTestNameOffsetLo = $3D
AllTestMenuTestNameOffsetHi = $3E
AllTestMenuTotalSkipped = $3F

Reserved_41 = $41 ; Used in the Implied Dummy Reads. It's probably best we never actually use this.

PostDMACyclesUntilTestInstruction = 13

Test_ZeroPageReserved = $50 ; through $5F
Test_ZeroPageReserved2 = $60 ; through $6F (rarely used, but let's still avoid putting engine stuff here.)


TESTHighlightTextCopy = $7A

suiteAttributeCopy = $7E

suitePointerList = $80

suiteExecPointerList = $A0

Reserved_C1 = $C1 ; Used in the Implied Dummy Reads. It's probably best we never actually use this.


Reserved_C8 = $C8; For my "unofficial opcodes are correct length" tests, I use [Two-Byte-Opcode][INY], and then check the value of Y. Since INY is $C8, I'd like to avoid corrupting something stored in byte C8.

Reserved_E1 = $E1 ; Used in the Implied Dummy Reads. It's probably best we never actually use this.

Debug_EC = $EC 	; This is used to see how far an emulator gets before hanging when loading the main menu.

Copy_X2 = $ED	; These are exclusively used to keep registers from before RunTest from being modified during a test, so they can be restored after the test.
Copy_Y2 = $EE	; ^
Copy_A2 = $EF	; ^

PPUCTRL_COPY = $F0
PPUMASK_COPY = $F1

Copy_SP = $FA
Copy_SP2 = $FB
Copy_Flags = $FC
Copy_X = $FD
Copy_Y = $FE
Copy_A = $FF


PowerOnRAM = $300
PowerOnVRAM = $320
PowerOnPalette = $340
PowerOnTest_PPUReset = $360 ; 1 byte. Pass/fail the PPU Reset flag test.
PowerOn_A = $370
PowerOn_X = $371
PowerOn_Y = $372
PowerOn_SP = $373
PowerOn_P = $374

PowerOn_MagicNumber = $3F0

;$400 to $4FF is where I store the results of the tests.

result_Unimplemented = $0400
result_CPUInstr = $0401
result_RAMMirror = $0403
result_PPURegMirror = $0404
result_ROMnotWritable = $0405
result_DummyReads = $0406
result_DummyWrites = $0407
result_OpenBus = $0408

result_UnOp_SLO_03 = $409
result_UnOp_SLO_07 = $40A
result_UnOp_SLO_0F = $40B
result_UnOp_SLO_13 = $40C
result_UnOp_SLO_17 = $40D
result_UnOp_SLO_1B = $40E
result_UnOp_SLO_1F = $40F

result_UnOp_ANC_0B	= $410
result_UnOp_ANC_2B	= $411
result_UnOp_ASR_4B	= $412
result_UnOp_ARR_6B	= $413
result_UnOp_ANE_8B	= $414
result_UnOp_LXA_AB	= $415
result_UnOp_AXS_CB	= $416
result_UnOp_SBC_EB	= $417

result_UnOp_RLA_23 = $419
result_UnOp_RLA_27 = $41A
result_UnOp_RLA_2F = $41B
result_UnOp_RLA_33 = $41C
result_UnOp_RLA_37 = $41D
result_UnOp_RLA_3B = $41E
result_UnOp_RLA_3F = $41F

result_UnOp_SRE_43 = $420
result_UnOp_SRE_47 = $47F ; It's pretty funny, but I need address $421 to always be $00. (see Implied Dummy Reads where bit 5 of the opcode is set.)
result_UnOp_SRE_4F = $422
result_UnOp_SRE_53 = $423
result_UnOp_SRE_57 = $424
result_UnOp_SRE_5B = $425
result_UnOp_SRE_5F = $426

result_UnOp_RRA_63 = $427
result_UnOp_RRA_67 = $428
result_UnOp_RRA_6F = $429
result_UnOp_RRA_73 = $42A
result_UnOp_RRA_77 = $42B
result_UnOp_RRA_7B = $42C
result_UnOp_RRA_7F = $42D

result_UnOp_SAX_83 = $42E
result_UnOp_SAX_87 = $42F
result_UnOp_SAX_8F = $430
result_UnOp_SAX_97 = $431
result_UnOp_LAX_A3 = $432
result_UnOp_LAX_A7 = $433
result_UnOp_LAX_AF = $434
result_UnOp_LAX_B3 = $435
result_UnOp_LAX_B7 = $436
result_UnOp_LAX_BF = $437

result_UnOp_DCP_C3 = $438
result_UnOp_DCP_C7 = $439
result_UnOp_DCP_CF = $43A
result_UnOp_DCP_D3 = $43B
result_UnOp_DCP_D7 = $43C
result_UnOp_DCP_DB = $43D
result_UnOp_DCP_DF = $43E

result_UnOp_ISC_E3 = $43F
result_UnOp_ISC_E7 = $440
result_UnOp_ISC_EF = $441
result_UnOp_ISC_F3 = $442
result_UnOp_ISC_F7 = $443
result_UnOp_ISC_FB = $444
result_UnOp_ISC_FF = $445

result_UnOp_SHA_93 = $446
result_UnOp_SHA_9F = $447
result_UnOp_SHS_9B = $448
result_UnOp_SHY_9C = $449
result_UnOp_SHX_9E = $44A
result_UnOp_LAE_BB = $44B

result_DMA_Plus_2007R = $44C
result_ProgramCounter_Wraparound = $44D
result_PPUIOOpenBus = $044E
result_DMA_Plus_2007W = $44F

result_VBlank_Beginning = $450
result_VBlank_End = $451
result_NMI_Control = $452
result_NMI_Timing = $453
result_NMI_Suppression = $454
result_NMI_VBL_End = $455
result_NMI_Disabled_VBL_Start = $456

result_Sprite0Hit_Behavior = $457
result_ArbitrarySpriteZero = $458
result_SprOverflow_Behavior = $459
result_MisalignedOAM_Behavior = $45A
result_Address2004_Behavior = $45B
result_APURegActivation = $45C
result_DMA_Plus_4015R = $45D
result_DMA_Plus_4016R = $45E
result_ControllerStrobing = $45F

result_InstructionTiming = $460
result_IFlagLatency = $461
result_NmiAndBrk = $462
result_NmiAndIrq = $463

result_RMW2007 = $464

result_APULengthCounter = $465
result_APULengthTable = $466
result_FrameCounterIRQ = $467
result_FrameCounter4Step = $468
result_FrameCounter5Step = $469
result_DeltaModulationChannel = $46A
result_DMABusConflict = $46B
result_DMA_Plus_OpenBus = $46C

result_ImpliedDummyRead = $46D

result_AddrMode_AbsIndex = $46E
result_AddrMode_ZPgIndex = $46F
result_AddrMode_Indirect = $470
result_AddrMode_IndIndeX = $471
result_AddrMode_IndIndeY = $472
result_AddrMode_Relative = $473

result_DecimalFlag = $474
result_BFlag = $475

result_PPUReadBuffer = $476

result_DMCDMAPlusOAMDMA = $477
result_ImplicitDMAAbort = $478
result_ExplicitDMAAbort = $479

result_ControllerClocking = $47A

result_OAM_Corruption = $47B

result_JSREdgeCases = $47C
result_AllNOPs = $47D

result_PaletteRAMQuirks = $47E
;	47F is used.If you add a new test, don't forget to skip that value.
result_INC4014 = $480
result_AttributesAsTiles = $481
result_tRegisterQuirks = $482
result_StaleBGShiftRegisters = $483
result_Scanline0Sprites = $484
result_CHRROMIsNotWritable = $485
result_RenderingFlagBehavior = $486
result_BGSerialIn = $487

result_DMA_Plus_2002R = $488
result_SuddenlyResizeSprite = $489
result_Rendering2007Read = $48A
result_BranchDummyRead = $48B
result_2004_Stress = $48C
result_2002FlagClearTiming = $48D
result_2007_Stress = $48E
result_StaleSpriteShiftRegs = $48F

result_InternalDataBus = $490
result_ALERead = $491
result_HybridAddresses = $492
result_FrozenOAM2Inc = $493
result_MisalignedOAMDMA = $494
result_MisalignedOAM2Addr = $495

result_DMALandingOnWrite = $496
result_DMCReloadTiming = $497
result_DMCPlaybackRate = $498

result_DrawTest = $03FF	; page 3 omits the test from the all-test-result-table.

;$500 is dedicated to RAM needed for tests.
;$600 is dedicated to the IRQ routine
;$700 is dedicated to the NMI routine.

	;;;; ASSEMBLY CODE ;;;;
	.org $8000
	; The open bus test needs to make sure an inaccurate emulation of open bus will fall into test code, so this function here is a fail condition of the open bus test.
OpenBusTestFakedOpenBusBehavior:
	NOP	; An incorrect implementation of open bus might execute all the way to here from address $5000.
	NOP	; The two NOPs are for alignment, and this BRK takes the PC to some "test failed" handler.
	BRK	; Pushes 3 bytes to the stack, and moves the PC to the address determined by $FFFE, which is address $0600.
	
CannotWriteToROM_01:
	.byte $01; This value is used in the "Cannot write to ROM" test.
	
RESET:	            ; This ROM, despite the guidance of the NesDev Wiki's "startup code", writes a bunch of uninitialized registers, and reads uninitialized RAM. Intentionally.
	STA <$00		; First thing we do at power on is store A to address $00 as a temporary place to hold it. This does not modify the CPU flags.
	PHP				; Push the processor flags...
	PLA				; ... and pull them off.
	AND #$CF		; Remove the B flag, and other garbage flag.
	STA <$01		; And store this somewhere temporary.
	LDA PowerOn_MagicNumber	; Before we store these to the "test results", let's verify this is a cold boot and not a warm boot.
	CMP #$5A		; Assume a cold boot won't have this value here.
	BEQ RESET_SkipPowerOnTests	; If the value was $5A, skip storing stuff to RAM.
	LDA <$00		; Okay cool, it's a cold boot. Let's start storing some stuff. Copy the value we set aside...
	STA PowerOn_A	; And store the value for use in TEST_PowerOnState_CPU_Registers
	STY PowerOn_Y	; Ditto for the Y register.
	STX PowerOn_X	; And the X register.
	TSX				; Let's fetch the stack pointer...
	STX PowerOn_SP	; And store it for that test.
	LDA <$01		; We stored the flags here, so let's copy these...
	STA PowerOn_P	; And paste it in RAM.
RESET_SkipPowerOnTests:

	SEI		 ; Time for some regular power on code. Fun fact: The I flag is already set at power on and when hitting reset. The CPU just does that. So this line isn't needed.
	CLD		 ; Disable the Decimal Flag. Who knows, maybe you hit reset in the middle of the Decimal Flag test.
	LDX #$EF ; Due to some tests modifying the stack pointer, it's convenient to put it at EF instead of FF.
	TXS		 ; This prevents some tests where the resulting stack pointer is 00 from pushing data, and overwriting the bottom of the stack.
	LDA #$40
	STA $4017; Disable the APU Frame Counter IRQ.
TEST_PPUResetFlag:
	; All throughout this ROM, you will see me label the various tests like so:
	; 3 semicolons, the error code that will appear if the test fails here, the name of the test in square brackets, then a description of what is being tested.
	; Here's an example:
	
	;;; Test 1 [PPU Reset Flag]: Are PPU Registers writable before the first pre-render line? ;;;
	; They shouldn't be, as that's the job of the PPU Reset Flag! (NOTE: Not every console has this behavior!)
	; Let's see if the PPU Reset flag exists.
	LDA #$27
	STA $2006 ; "magic address" (Writing to $2006 twice will update the 'v' register of the PPU)
	LDA #$BF
	STA $2006 ; 'v' = $27BF
	LDA #$5A  ; "magic number". All over this ROM, you will frequently see me using the value $5A for tests. That's 01011010 in binary, and I just assume that if something goes wrong, it won't stumble on that number by random chance.
	STA $2007
	; Okay, I'll be back in 2 frames to check on you...
	LDX #$FF  ; We're going to stall for VBlank, increment X, then X=0, so we're going to stall until next VBlank yet again.
	LDA $2002
VblLoop:
	LDA $2002   ; This is PPU_STATUS. Bit 7 tells us if the PPU is currently in VBlank or not.
	BPL VblLoop ; So if bit 7 is 0 (we are not in VBlank) the Negative flag is not set, so "Branch of Plus" will be taken.
	INX	; X++
	BEQ VblLoop ; If X is zero, we do this again.
	; Now that the PPU is responsive, let's copy the resting values.
	LDA PowerOn_MagicNumber	; Check again if this is a cold or a warm boot.
	CMP #$5A				
	BEQ PostResetFlagTest	; If this is a warm boot, skip copying the uninitialized RAM and VRAM.

	JSR Read32NametableBytes
	JSR ReadPaletteRAM
	
	; Let's also see if the magic number was written to VRAM, to verify if the reset flag exists.
	; It's worth noting that in its current state, this test fails on my console. I assume this has something to do with the flash cart I'm using.
	LDA #6
	STA PowerOnTest_PPUReset ; set to FAIL (error code $1) by default. Overwrite with PASS if it passes.
	LDA #$27
	STA $2006
	LDA #$BF
	STA $2006 ; Set 'v' back to where we attempted to write our magic number.
	LDA $2007 ; load buffer
	LDA $2007 ; read buffer
	CMP #$5A
	BEQ PostResetFlagTest	; If A = $5A at this point, you fail the test since that means we wrote to VRAM before the PPU reset flag cleared. (Or uninitialized VRAM there was $5A?)
	; The value of $5A was not written to VRAM, so the reset flag does exist!
	LDA #1
	STA PowerOnTest_PPUReset ; Store a passing result here.
	; I also indicate whenever a test is over with the following comment:
	;; END OF TEST ;;		
PostResetFlagTest:	
	JSR DisableRendering
	
	; With uninitialized values from VRAM and Palette RAM copied for future reference, let's overwrite the palette and nametable.
	JSR SetUpDefaultPalette
	JSR ClearRAMExceptPage3 ; Page 3 holds a copy of uninitialized RAM, VRAM, Palette RAM...
	JSR VerifyJSRBehavior
	JSR ClearNametable
	LDA #$5A
	STA PowerOn_MagicNumber ; At this point, let's write our magic number to RAM, indicating that any reset after this point is a warm boot.
							; So now if the reset button is pressed, we skip writing to the results of TEST_PowerOnState_CPU_Registers, and skip running the PPU reset flag test.
							; I guess that means you could hit the reset button at any point before this to ruin the results of those tests.
							; I'm not sure why you would do that though...
ReloadMainMenu: ; There's an option to run every test in the ROM, and it draws a table of the results. This will run when exiting that screen with the table.
	; If your emulator fails to reach the main menu of this ROM, check the value of address $EC.
	; This can help inform you of specifically where your emulator hangs.
	INC <Debug_EC ; 00 -> 01
	JSR ClearPage2 ; Page 2 is used for OAM.
	JSR OAMDMAWithPage2
	
	LDA #0
	STA <dontSetPointer
	INC <Debug_EC ; 01 -> 02
	; set up the NMI routine.
	JSR SetUpNMIRoutineForMainMenu
	
	LDA #0
	
	STA $6000 ; An incorrect open bus implementation might end up executing address $6000, so let's initialize these 3 bytes to BRKs.
	STA $6001 ; Though I would prefer if this was a NES 2.0 cartridge without any PRG RAM, so writing here might do nothing anyway.
	STA $6002 ; There's still a good chance an emulator doesn't support NES 2.0 and just puts PRG RAM here anyway.
	
	INC <Debug_EC ; 03 -> 04
	JSR WaitForVBlank
	INC <Debug_EC ; 04 -> 05
	JSR TEST_VblankSync_PreTest; Initialize result_VblankSync_PreTest
	INC <Debug_EC ; 05 -> 06
	JSR DMASync ; Initialize result_DMCDMASync_PreTest
	
	LDA #$FF
	STA <menuCursorYPos
	
	LDA #Low(Suite_CPUBehavior)
	STA <suitePointer
	LDA #High(Suite_CPUBehavior)
	STA <suitePointer+1
	INC <Debug_EC ; 06 -> 07
	JSR LoadSuiteMenu	; Determine all the tests on the current page, and store the pointers in RAM.
	INC <Debug_EC ; 07 -> 08
	JSR DrawPageNumber	; Draw the correct page number at the top of the screen.
	INC <Debug_EC ; 08 -> 09
	JSR WaitForVBlank	; Stall until the PPU is in VBlank.
	JSR ResetScroll		; Set the ppu 'v' and 't' registers to $2000, and reset the fine scroll values as well.
	JSR EnableFullRendering; Enable rendering the background.
	JSR EnableNMI		; Enable the Non Maskable Interrupt.
	INC <Debug_EC ; 09 -> 0A
	; If your emulator hangs here, you probably haven't implemented the NMI?
	
InfiniteLoop:
	JMP InfiniteLoop	; This is the spinning loop while I wait for the NMI to occur.
;;;;;;;;;;;;;;;;;;;;
	
VerifyJSRBehavior:
	; Let's also verify that JSR is pushing the correct values to the stack.
	; A handful of my subroutines pull off the values pushed by JSR, and use them to read data stored next to the JSR instruction.
	; I need my code to still be able to load the menu even if the JSR return addresses are wrong.
	; To verify this, I'll just put a JSR at address $0000, and jump there.
	LDA #$20 ; JSR
	STA <$00
	LDA #Low(VerifyReturnAddressesAreCorrect)
	STA <$01
	LDA #High(VerifyReturnAddressesAreCorrect)
	STA <$02
	LDA #$60 ; RTS
	STA <$03
	INC <Debug_EC ; 02 -> 03
	JSR $0000 ; Verify return addresses pushed by JSR are correct.	
	RTS
;;;;;;;
	
	.org $8100
	; Menu Data

	; Here is how the pages of tests are organized.
TableTable:
	.word Suite_CPUBehavior
	.word Suite_CPUInstructions
	.word Suite_UnofficialOps_SLO
	.word Suite_UnofficialOps_RLA
	.word Suite_UnofficialOps_SRE
	.word Suite_UnofficialOps_RRA
	.word Suite_UnofficialOps__AX
	.word Suite_UnofficialOps_DCP
	.word Suite_UnofficialOps_ISC
	.word Suite_UnofficialOps_SH_
	.word Suite_UnofficialOps_Immediates
	.word Suite_CPUInterrupts
	.word Suite_DMATests
	.word Suite_APUTiming
	.word Suite_CPUBehavior2
	.word Suite_PowerOnState
	.word Suite_PPUBehavior
	.word Suite_PPUTiming
	.word Suite_SpriteZeroHits
	.word Suite_PPUMisc
	.word Suite_AdvancedBGEval
	.word Suite_AdvancedSpriteEval
EndTableTable:

	; I'm not a huge fan of using macros in this ROM, since they make the ASM code look different than the compiled bytes, and thus harder to debug.
	; This macro is just a series of bytes and words though, so it's not too hard to read.
table .macro
	.byte \1
	.byte \2
	.word \3
	.word \4
	.endm
	
	; This is just an absurd byte-saving measure where I substitute the word "absolute" for a single character in the ROM.
tblf1 .macro
	.byte \1
	.byte \2
	.byte \3
	.word \4
	.word \5
	.endm
	
	; This is just an absurd byte-saving measure where I substitute the word "absolute" for a single character in the ROM, but then I need to add a ",X" afterwards.
tblf2 .macro
	.byte \1
	.byte \2
	.byte \3
	.byte \4
	.word \5
	.word \6
	.endm

str_Indirect = $F0
str_ZeroPage = $F1
str_Absolute = $F2
str_Immediate = $F3
str_UnofficialInstructions = $F4

TestPages:	; I just made this label for ease of searching.

	;; CPU Behavior ;;
Suite_CPUBehavior:
	.byte "CPU Behavior", $FF
	table "ROM is not writable",  $FF, result_ROMnotWritable,            TEST_ROMnotWritable
	table "RAM Mirroring",        $FF, result_RAMMirror,                 TEST_RamMirroring
	table "PC Wraparound",        $FF, result_ProgramCounter_Wraparound, Test_ProgramCounter_Wraparound
	table "The Decimal Flag",     $FF, result_DecimalFlag,               TEST_DecimalFlag
	table "The B Flag",           $FF, result_BFlag,                     TEST_BFlag
	table "Dummy read cycles",    $FF, result_DummyReads,                TEST_DummyReads
	table "Dummy write cycles",   $FF, result_DummyWrites,               TEST_DummyWrites
	table "Open Bus",             $FF, result_OpenBus,                   TEST_OpenBus
	table "All NOP instructions", $FF, result_AllNOPs,                   TEST_AllNOPs
	.byte $FF
	
Suite_CPUInstructions:
	.byte "Addressing mode wraparound", $FF
	table "Absolute Indexed",  $FF, result_AddrMode_AbsIndex, TEST_AddrMode_AbsIndex
	table "Zero Page Indexed", $FF, result_AddrMode_ZPgIndex, TEST_AddrMode_ZPgIndex
	table "Indirect",          $FF, result_AddrMode_Indirect, TEST_AddrMode_Indirect
	table "Indirect, X",       $FF, result_AddrMode_IndIndeX, TEST_AddrMode_IndIndeX
	table "Indirect, Y",       $FF, result_AddrMode_IndIndeY, TEST_AddrMode_IndIndeY
	table "Relative",          $FF, result_AddrMode_Relative, TEST_AddrMode_Relative
	.byte $FF
	
	;; Unofficial Instructions: SLO ;;
Suite_UnofficialOps_SLO:
	.byte str_UnofficialInstructions
	.byte "SLO", $FF
	tblf2 "$03   SLO", str_Indirect, ",X", $FF, result_UnOp_SLO_03, TEST_SLO_03
	tblf1 "$07   SLO", str_ZeroPage,       $FF, result_UnOp_SLO_07, TEST_SLO_07
	tblf1 "$0F   SLO", str_Absolute,       $FF, result_UnOp_SLO_0F, TEST_SLO_0F
	tblf2 "$13   SLO", str_Indirect, ",Y", $FF, result_UnOp_SLO_13, TEST_SLO_13
	tblf2 "$17   SLO", str_ZeroPage, ",X", $FF, result_UnOp_SLO_17, TEST_SLO_17
	tblf2 "$1B   SLO", str_Absolute, ",Y", $FF, result_UnOp_SLO_1B, TEST_SLO_1B
	tblf2 "$1F   SLO", str_Absolute, ",X", $FF, result_UnOp_SLO_1F, TEST_SLO_1F
	.byte $FF
	
	;; Unofficial Instructions: RLA ;;
Suite_UnofficialOps_RLA:
	.byte str_UnofficialInstructions
	.byte "RLA", $FF
	tblf2 "$23   RLA", str_Indirect, ",X", $FF, result_UnOp_RLA_23, TEST_RLA_23
	tblf1 "$27   RLA", str_ZeroPage,       $FF, result_UnOp_RLA_27, TEST_RLA_27
	tblf1 "$2F   RLA", str_Absolute,       $FF, result_UnOp_RLA_2F, TEST_RLA_2F
	tblf2 "$33   RLA", str_Indirect, ",Y", $FF, result_UnOp_RLA_33, TEST_RLA_33
	tblf2 "$37   RLA", str_ZeroPage, ",X", $FF, result_UnOp_RLA_37, TEST_RLA_37
	tblf2 "$3B   RLA", str_Absolute, ",Y", $FF, result_UnOp_RLA_3B, TEST_RLA_3B
	tblf2 "$3F   RLA", str_Absolute, ",X", $FF, result_UnOp_RLA_3F, TEST_RLA_3F
	.byte $FF
	
	;; Unofficial Instructions: SRE ;;
Suite_UnofficialOps_SRE:
	.byte str_UnofficialInstructions
	.byte "SRE", $FF
	tblf2 "$43   SRE", str_Indirect, ",X", $FF, result_UnOp_SRE_43, TEST_SRE_43
	tblf1 "$47   SRE", str_ZeroPage,       $FF, result_UnOp_SRE_47, TEST_SRE_47
	tblf1 "$4F   SRE", str_Absolute,       $FF, result_UnOp_SRE_4F, TEST_SRE_4F
	tblf2 "$53   SRE", str_Indirect, ",Y", $FF, result_UnOp_SRE_53, TEST_SRE_53
	tblf2 "$57   SRE", str_ZeroPage, ",X", $FF, result_UnOp_SRE_57, TEST_SRE_57
	tblf2 "$5B   SRE", str_Absolute, ",Y", $FF, result_UnOp_SRE_5B, TEST_SRE_5B
	tblf2 "$5F   SRE", str_Absolute, ",X", $FF, result_UnOp_SRE_5F, TEST_SRE_5F
	.byte $FF
	
	;; Unofficial Instructions: RRA ;;
Suite_UnofficialOps_RRA:
	.byte str_UnofficialInstructions
	.byte "RRA", $FF
	tblf2 "$63   RRA", str_Indirect, ",X", $FF, result_UnOp_RRA_63, TEST_RRA_63
	tblf1 "$67   RRA", str_ZeroPage,       $FF, result_UnOp_RRA_67, TEST_RRA_67
	tblf1 "$6F   RRA", str_Absolute,       $FF, result_UnOp_RRA_6F, TEST_RRA_6F
	tblf2 "$73   RRA", str_Indirect, ",Y", $FF, result_UnOp_RRA_73, TEST_RRA_73
	tblf2 "$77   RRA", str_ZeroPage, ",X", $FF, result_UnOp_RRA_77, TEST_RRA_77
	tblf2 "$7B   RRA", str_Absolute, ",Y", $FF, result_UnOp_RRA_7B, TEST_RRA_7B
	tblf2 "$7F   RRA", str_Absolute, ",X", $FF, result_UnOp_RRA_7F, TEST_RRA_7F
	.byte $FF
	
	;; Unofficial Instructions: .AX ;;
Suite_UnofficialOps__AX:
	.byte str_UnofficialInstructions
	.byte "*AX", $FF
	tblf2 "$83   SAX", str_Indirect, ",X", $FF, result_UnOp_SAX_83, TEST_SAX_83
	tblf1 "$87   SAX", str_ZeroPage,       $FF, result_UnOp_SAX_87, TEST_SAX_87
	tblf1 "$8F   SAX", str_Absolute,       $FF, result_UnOp_SAX_8F, TEST_SAX_8F
	tblf2 "$97   SAX", str_ZeroPage, ",Y", $FF, result_UnOp_SAX_97, TEST_SAX_97
	tblf2 "$A3   LAX", str_Indirect, ",X", $FF, result_UnOp_LAX_A3, TEST_LAX_A3
	tblf1 "$A7   LAX", str_ZeroPage,       $FF, result_UnOp_LAX_A7, TEST_LAX_A7
	tblf1 "$AF   LAX", str_Absolute,       $FF, result_UnOp_LAX_AF, TEST_LAX_AF
	tblf2 "$B3   LAX", str_Indirect, ",Y", $FF, result_UnOp_LAX_B3, TEST_LAX_B3
	tblf2 "$B7   LAX", str_ZeroPage, ",Y", $FF, result_UnOp_LAX_B7, TEST_LAX_B7
	tblf2 "$BF   LAX", str_Absolute, ",Y", $FF, result_UnOp_LAX_BF, TEST_LAX_BF
	.byte $FF
	
	;; Unofficial Instructions: DCP ;;
Suite_UnofficialOps_DCP:
	.byte str_UnofficialInstructions
	.byte "DCP", $FF
	tblf2 "$C3   DCP", str_Indirect, ",X", $FF, result_UnOp_DCP_C3, TEST_DCP_C3
	tblf1 "$C7   DCP", str_ZeroPage,       $FF, result_UnOp_DCP_C7, TEST_DCP_C7
	tblf1 "$CF   DCP", str_Absolute,       $FF, result_UnOp_DCP_CF, TEST_DCP_CF
	tblf2 "$D3   DCP", str_Indirect, ",Y", $FF, result_UnOp_DCP_D3, TEST_DCP_D3
	tblf2 "$D7   DCP", str_ZeroPage, ",X", $FF, result_UnOp_DCP_D7, TEST_DCP_D7
	tblf2 "$DB   DCP", str_Absolute, ",Y", $FF, result_UnOp_DCP_DB, TEST_DCP_DB
	tblf2 "$DF   DCP", str_Absolute, ",X", $FF, result_UnOp_DCP_DF, TEST_DCP_DF
	.byte $FF
	
	;; Unofficial Instructions: ISC ;;
Suite_UnofficialOps_ISC:
	.byte str_UnofficialInstructions
	.byte "ISC", $FF
	tblf2 "$E3   ISC", str_Indirect, ",X", $FF, result_UnOp_ISC_E3, TEST_ISC_E3
	tblf1 "$E7   ISC", str_ZeroPage,       $FF, result_UnOp_ISC_E7, TEST_ISC_E7
	tblf1 "$EF   ISC", str_Absolute,       $FF, result_UnOp_ISC_EF, TEST_ISC_EF
	tblf2 "$F3   ISC", str_Indirect, ",Y", $FF, result_UnOp_ISC_F3, TEST_ISC_F3
	tblf2 "$F7   ISC", str_ZeroPage, ",X", $FF, result_UnOp_ISC_F7, TEST_ISC_F7
	tblf2 "$FB   ISC", str_Absolute, ",Y", $FF, result_UnOp_ISC_FB, TEST_ISC_FB
	tblf2 "$FF   ISC", str_Absolute, ",X", $FF, result_UnOp_ISC_FF, TEST_ISC_FF
	.byte $FF
	
	;; Unofficial Instructions: SH_ ;;
Suite_UnofficialOps_SH_:
	.byte str_UnofficialInstructions
	.byte "SH*", $FF
	tblf2 "$93   SHA", str_Indirect, ",Y", $FF, result_UnOp_SHA_93, TEST_SHA_93
	tblf2 "$9F   SHA", str_Absolute, ",Y", $FF, result_UnOp_SHA_9F, TEST_SHA_9F
	tblf2 "$9B   SHS", str_Absolute, ",Y", $FF, result_UnOp_SHS_9B, TEST_SHS_9B
	tblf2 "$9C   SHY", str_Absolute, ",X", $FF, result_UnOp_SHY_9C, TEST_SHY_9C
	tblf2 "$9E   SHX", str_Absolute, ",Y", $FF, result_UnOp_SHX_9E, TEST_SHX_9E
	tblf2 "$BB   LAE", str_Absolute, ",Y", $FF, result_UnOp_LAE_BB, TEST_LAE_BB
	.byte $FF
	
	;; Unofficial Instructions: The Immediate group ;;
Suite_UnofficialOps_Immediates:
	.byte "Unofficial Immediates", $FF
	tblf1 "$0B   ANC", str_Immediate, $FF, result_UnOp_ANC_0B, TEST_ANC_0B
	tblf1 "$2B   ANC", str_Immediate, $FF, result_UnOp_ANC_2B, TEST_ANC_2B
	tblf1 "$4B   ASR", str_Immediate, $FF, result_UnOp_ASR_4B, TEST_ASR_4B
	tblf1 "$6B   ARR", str_Immediate, $FF, result_UnOp_ARR_6B, TEST_ARR_6B
	tblf1 "$8B   ANE", str_Immediate, $FF, result_UnOp_ANE_8B, TEST_ANE_8B
	tblf1 "$AB   LXA", str_Immediate, $FF, result_UnOp_LXA_AB, TEST_LXA_AB
	tblf1 "$CB   AXS", str_Immediate, $FF, result_UnOp_AXS_CB, TEST_AXS_CB
	tblf1 "$EB   SBC", str_Immediate, $FF, result_UnOp_SBC_EB, TEST_SBC_EB
	.byte $FF
	
	;; CPU Interrupts ;;
Suite_CPUInterrupts:
	.byte "CPU Interrupts", $FF
	table "Interrupt flag latency", $FF, result_IFlagLatency, TEST_IFlagLatency
	table "NMI Overlap BRK",        $FF, result_NmiAndBrk,    TEST_NmiAndBrk
	table "NMI Overlap IRQ",        $FF, result_NmiAndIrq,    TEST_NmiAndIrq
	.byte $FF
	
	;; DMA Tests ;;
Suite_DMATests:
	.byte "APU Registers and DMA tests", $FF	
	table "DMA + Open Bus",        $FF, result_DMA_Plus_OpenBus, TEST_DMA_Plus_OpenBus
	table "DMA + $2002 Read",      $FF, result_DMA_Plus_2002R,   TEST_DMA_Plus_2002R
	table "DMA + $2007 Read",      $FF, result_DMA_Plus_2007R,   TEST_DMA_Plus_2007R
	table "DMA + $2007 Write",     $FF, result_DMA_Plus_2007W,   TEST_DMA_Plus_2007W
	table "DMA + $4015 Read",      $FF, result_DMA_Plus_4015R,   TEST_DMA_Plus_4015R
	table "DMA + $4016 Read",      $FF, result_DMA_Plus_4016R,   TEST_DMA_Plus_4016R
	table "DMC DMA Bus Conflicts", $FF, result_DMABusConflict,   TEST_DMABusConflict
	table "DMC DMA + OAM DMA",     $FF, result_DMCDMAPlusOAMDMA, TEST_DMCDMAPlusOAMDMA
	table "Explicit DMA Abort",    $FF, result_ExplicitDMAAbort, TEST_ExplicitDMAAbort
	table "Implicit DMA Abort",    $FF, result_ImplicitDMAAbort, TEST_ImplicitDMAAbort
	.byte $FF
	
	;; APU Tests ;;
Suite_APUTiming:
	.byte "APU Tests", $FF
	table "Length Counter",           $FF, result_APULengthCounter,       TEST_APULengthCounter
	table "Length Table",             $FF, result_APULengthTable,         TEST_APULengthTable
	table "Frame Counter IRQ",        $FF, result_FrameCounterIRQ,        TEST_FrameCounterIRQ
	table "Frame Counter 4-step",     $FF, result_FrameCounter4Step,      TEST_FrameCounter4Step
	table "Frame Counter 5-step",     $FF, result_FrameCounter5Step,      TEST_FrameCounter5Step
	table "Delta Modulation Channel", $FF, result_DeltaModulationChannel, TEST_DeltaModulationChannel
	table "APU Register Activation",  $FF, result_APURegActivation,       TEST_APURegActivation
	table "Controller Strobing",      $FF, result_ControllerStrobing,     TEST_ControllerStrobing
	table "Controller Clocking",      $FF, result_ControllerClocking,     TEST_ControllerClocking
	.byte $FF

	;; CPU Behavior 2 ;;
Suite_CPUBehavior2:
	.byte "CPU Behavior 2", $FF
	table "Instruction Timing",   $FF, result_InstructionTiming, TEST_InstructionTiming
	table "Implied Dummy Reads",  $FF, result_ImpliedDummyRead,  TEST_ImpliedDummyRead
	table "Branch Dummy Reads",   $FF, result_BranchDummyRead,   TEST_BranchDummyRead
	table "JSR Edge Cases",       $FF, result_JSREdgeCases,      TEST_JSREdgeCases
	table "Internal Data Bus",    $FF, result_InternalDataBus,   TEST_InternalDataBus
	table "DMA Landing on Write", $FF, result_DMALandingOnWrite, TEST_DMALandingOnWrite
	table "DMC Reload Timing",    $FF, result_DMCReloadTiming,   TEST_DMCReloadTiming
	table "DMC Playback Rate",    $FF, result_DMCPlaybackRate,   TEST_DMCPlaybackRate
	.byte $FF

	;; Power On State ;;
Suite_PowerOnState:
	.byte "Power On State", $FF
	table "PPU Reset Flag", $FF, result_DrawTest,   TEST_PowerOnState_PPU_ResetFlag
	table "CPU RAM",        $FF, result_DrawTest,   TEST_PowerOnState_CPU_RAM
	table "CPU Registers",  $FF, result_DrawTest,   TEST_PowerOnState_CPU_Registers
	table "PPU RAM",        $FF, result_DrawTest,   TEST_PowerOnState_PPU_RAM
	table "Palette RAM",    $FF, result_DrawTest,   TEST_PowerOnState_PPU_Palette
	.byte $FF
	
	;; PPU Behavior ;;
Suite_PPUBehavior:
	.byte "PPU Behavior", $FF
	table "CHR ROM is not writable", $FF, result_CHRROMIsNotWritable,   TEST_CHRROMIsNotWritable
	table "PPU Register Mirroring",  $FF, result_PPURegMirror,          TEST_PPURegMirroring
	table "PPU Register Open Bus",	 $FF, result_PPUIOOpenBus,          TEST_PPU_IO_Open_Bus
	table "PPU Read Buffer",         $FF, result_PPUReadBuffer,         TEST_PPUReadBuffer
	table "Palette RAM Quirks",      $FF, result_PaletteRAMQuirks,      TEST_PaletteRAMQuirks
	.byte $FF
	
	;; PPU VBL Timing ;;
Suite_PPUTiming:
	.byte "PPU VBlank Timing", $FF
	table "VBlank beginning",       $FF, result_VBlank_Beginning,       TEST_VBlank_Beginning
	table "VBlank end",             $FF, result_VBlank_End,             TEST_VBlank_End
	table "NMI Control",            $FF, result_NMI_Control,            TEST_NMI_Control
	table "NMI Timing",             $FF, result_NMI_Timing,             TEST_NMI_Timing
	table "NMI Suppression",        $FF, result_NMI_Suppression,        TEST_NMI_Suppression
	table "NMI at VBlank end",      $FF, result_NMI_VBL_End,            TEST_NMI_VBL_End
	table "NMI disabled at VBlank", $FF, result_NMI_Disabled_VBL_Start, TEST_NMI_Disabled_VBL_Start
	.byte $FF
	
	;; Sprite Zero Hits ;;
Suite_SpriteZeroHits:
	.byte "Sprite Evaluation", $FF
	table "Sprite overflow behavior", $FF, result_SprOverflow_Behavior,   TEST_SprOverflow_Behavior
	table "Sprite 0 Hit behavior",    $FF, result_Sprite0Hit_Behavior,    TEST_Sprite0Hit_Behavior
	table "$2002 flag timing",        $FF, result_2002FlagClearTiming,    TEST_2002FlagTiming
	table "Suddenly Resize Sprite",   $FF, result_SuddenlyResizeSprite,   TEST_SuddenlyResizeSprite
	table "Misaligned OAM DMA",       $FF, result_MisalignedOAMDMA,       TEST_MisalignedOAMDMA
	table "Arbitrary Sprite zero",    $FF, result_ArbitrarySpriteZero,    TEST_ArbitrarySpriteZero
	table "Misaligned OAM behavior",  $FF, result_MisalignedOAM_Behavior, TEST_MisalignedOAM_Behavior
	table "OAM Corruption",           $FF, result_OAM_Corruption,         TEST_OAM_Corruption
	.byte $FF
	
	;; PPU Misc ;;
Suite_PPUMisc:
	.byte "PPU Misc.", $FF
	table "t Register Quirks",        $FF, result_tRegisterQuirks,       TEST_tRegisterQuirks
	table "Address $2004 behavior",   $FF, result_Address2004_Behavior,  TEST_Address2004_Behavior
	table "INC $4014",                $FF, result_INC4014,               TEST_INC4014
	table "Rendering Flag Behavior",  $FF, result_RenderingFlagBehavior, TEST_RenderingFlagBehavior
	table "$2007 read w/ rendering",  $FF, result_Rendering2007Read,     TEST_Rendering2007Read
	table "$2004 Stress Test",        $FF, result_2004_Stress,           TEST_2004_Stress
	table "$2007 Stress Test",        $FF, result_2007_Stress,           TEST_2007_Stress


	;table "RMW $2007 Extra Write", $FF, result_RMW2007, TEST_RMW2007 ; Commented out for now. More research required.
	;table "Palette Corruption", $FF, result_Unimplemented, DebugTest (I did not write a test for this, because it relies on a specific cpu/ppu clock alignment.)
	.byte $FF
	
Suite_AdvancedBGEval:
	.byte "Advanced Background Evaluation", $FF
	table "Attributes As Tiles",      $FF, result_AttributesAsTiles,     TEST_AttributesAsTiles
	table "Stale BG Shift Registers", $FF, result_StaleBGShiftRegisters, TEST_StaleBGShiftRegisters
	table "BG Serial In",             $FF, result_BGSerialIn,            TEST_BGSerialIn
	table "ALE + Read",               $FF, result_ALERead,               TEST_ALERead
	table "Hybrid Addresses",         $FF, result_HybridAddresses,       TEST_HybridAddresses
	.byte $FF
	
Suite_AdvancedSpriteEval:
	.byte "Advanced Sprite Evaluation", $FF
	table "Sprites On Scanline 0",   $FF, result_Scanline0Sprites,     TEST_Scanline0Sprites
	table "Stale Sprite Shift Regs", $FF, result_StaleSpriteShiftRegs, TEST_StaleSpriteShiftRegs
	table "Frozen OAM2 Increment",   $FF, result_FrozenOAM2Inc,        TEST_FrozenOAM2Inc
	table "Misaligned OAM2 Address", $FF, result_MisalignedOAM2Addr,   TEST_MisalignedOAM2Addr

	.byte $FF



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;           MORE ENGINE STUFF             ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; I ran out of space in the engine section from $F000 - $FFFF, so I put some extra stuff here.

AutomaticallyRunEveryTestInROM:   ; This function is used to run every test in the ROM automatically.
	LDA #1
	STA <RunningAllTests          ; The "RunningAllTests" variable is used to prevent any graphical changes to the "running all tests screen".
	JSR DisableNMI                ; Disable the NMI.
	JSR DisableRendering		  ; Disable rendering.
	JSR ClearNametable			  ; Clear the nametable.
	LDA #0
	STA <dontSetPointer
	JSR PrintText				  ; Print "Running test 0" on screen.
	.word $21E8
	.byte "Running test 0", $FF
	JSR ResetScroll				  ; And fix the PPU scroll.
	LDY #0
	STY <PostAllTestTally
AutomaticallyRunEntireROM_Loop:
	JSR ResetScroll
	STY <menuTabXPos
	JSR SetUpSuitePointer         ; Set up the suite pointer.
	JSR LoadSuiteMenuNoRendering  ; Set up the menuHeight, and all the pointers for these tests and results.
	LDX #0
	JSR WaitForVBlank
AutomaticallyRunEntireROM_Loop2:  ; Run every test on page Y.
	TXA
	PHA
	ASL A
	TAX
	LDA <suitePointerList+1,X
	STA <$00
	PLA
	TAX
	LDA <$00
	CMP #3	; if the page used to store the results is page 3 instead of page 4, we skip this test.
	BEQ AREROM_RT_Skip
	STX <menuCursorYPos           ; The "menuCursorYPos" variable is used inside RunTest to determine what code to run.
	PHA
	TXA
	PHA
	TYA
	PHA
	LDA #$21
	STA $2006
	LDA #$F5
	STA $2006
	INC <PostAllTestTally
	LDA <PostAllTestTally
	JSR PrintByteDecimal_MinDigits
	JSR PrintTestName
	PLA
	TAY
	PLA
	TAX
	PLA
	JSR RunTest                   ; Run the test at index X of page Y.
	JSR WaitForVBlank
AREROM_RT_Skip:
	INX                           ; increment X until X=MenuHeight.
	CPX <menuHeight
	BNE AutomaticallyRunEntireROM_Loop2
	                              ; That was all the tests on page Y.
	INY                           ; Y++
	CPY #((EndTableTable - TableTable)/2) ; Compare Y with the total page count.
	BNE AutomaticallyRunEntireROM_Loop    ; And loop if there are more pages to run.
	; All tests are complete!
	LDA #0
	STA $4015
	JSR WaitForVBlank             ; Wait for VBland for the PPU register writes.
	LDA #0
	STA <RunningAllTests          ; Clear the "RunningAllTests" variable
	JSR ResetScroll               ; Reset the PPU scroll.
	; Let's draw a menu to render the results!
	JSR DisableRendering
	JSR ClearPage2
	LDA #1
	STA <$10 ; this is "ErrorCode" but since all the tests are over, let's use this to count the number of sprites I'm adding to OAM. Set to 1 by default just to avoid sprite zero hits on the menu.
	LDA #0
	STA <PostAllPassTally
	STA <PostAllTestTally
	JSR ClearNametable	
	JSR SetPPUADDRFromWord
	.byte $20, $E5
	LDA #$D0	; Upper left corner.
	STA $2007
	LDA #$D5	; horizontal bar.
	LDX #0
AREROM_MenuLoop1:
	STA $2007
	INX
	CPX #((EndTableTable - TableTable)/2) ; Compare X with the total page count.
	BNE AREROM_MenuLoop1
	LDA #$D1	; Upper right corner.
	STA $2007
	; And the tallest page has 10 tests, so let's make this ten tiles tall.
	JSR SetPPUADDRFromWord
	.byte $22, $45
	LDA #$D2	; Bottom left corner.
	STA $2007
	LDA #$D5	; horizontal bar.
	LDX #0
AREROM_MenuLoop2:
	STA $2007
	INX
	CPX #((EndTableTable - TableTable)/2) ; Compare X with the total page count.
	BNE AREROM_MenuLoop2
	LDA #$D3	; Bottom right corner.
	STA $2007
	; And set up the horizontal bars.
	LDA #4
	STA $2000	; keep NMI disabled, but set the increment mode to 32 instead of 1.
	JSR SetPPUADDRFromWord
	.byte $21, $05
	LDA #$D4	; horizontal bar.
	LDX #0
AREROM_MenuLoop3:
	STA $2007
	INX
	CPX #10 ; once X = 11, stop.
	BNE AREROM_MenuLoop3
	JSR SetPPUADDRFromWord
	.byte $21, $05+((EndTableTable - TableTable)/2)+1
	LDA #$D4	; horizontal bar.
	LDX #0
AREROM_MenuLoop4:
	STA $2007
	INX
	CPX #10 ; once X = 11, stop.
	BNE AREROM_MenuLoop4
	; Now to print the results of each test in columns corresponding to the pages and indexes into the pages.
	
	LDA #0
	STA <AllTestMenuTotalSkipped
	
AREROM_PageColumnLoop1:
	STY <menuTabXPos
	JSR SetUpSuitePointer         ; Set up the suite pointer.
	JSR LoadSuiteMenuNoRendering  ; Set up the menuHeight, and all the pointers for these tests and results.
	; set the v register to 2106 + Y
	LDA #$21
	STA $2006
	TYA
	CLC
	ADC #06
	STA $2006
	LDX #0
AREROM_PageColumnLoop2:           ; Check results of every test on the page Y.
	; Check for the "print" tests, like "CPU RAM at power on", which isn't really testing anything. These don't need to be counted.
	TXA
	PHA
	ASL A
	TAX
	LDA <suitePointerList+1,X
	STA <$00
	PLA
	TAX
	LDA <$00
	CMP #3	; if the page used to store the results is page 3 instead of page 4, we skip this test.
	BEQ AERROP_Skip
	INC <PostAllTestTally
	STX <Copy_X
	TXA
	ASL A
	TAX
	LDA [suitePointerList,X]	; read the result of test X of page Y
	CMP #$FF					; If the result is $FF, we actually skipped this test.
	BNE AREROM_PageEvaluate
AERROM_SkipTest:
	LDA #$C9					; Print a unique "square" tile to indicate that the test was skipped.
	STA $2007					; ^
	INC <AllTestMenuTotalSkipped
	JMP AERROP_Next
AREROM_PageEvaluate:
	AND #01
	BEQ AREROM_PrintFail ; If the result isn't 1, print the error code
	; and if it passes, print a blue square.
	INC <PostAllPassTally ; also increment the "pass tally"
	LDA #$FE
	STA $2007
	; If this test has multiple pass conditions (SHA/SHS tests, for instance) let's put a sprite here.
	LDA [suitePointerList,X]	; read the result of test X of page Y
	AND #$FE
	BEQ AERROP_Next	; Check if there's an "error code". If not, move on.
	; If so, let's figure out what the coordinates of this test is.
	; X is, humorously going to give us the Y coordinate, and Y is likewise the X coordinate.
	; starting at X coordinate $30, and Y coordinate $40 (-1)
	; Each value of X or Y translates to 8 pixels.
	PHA
	STX <Copy_X2
	LDA <$10	; load the OAM index
	ASL A
	ASL A
	TAX			; transfer to X
	LDA <Copy_X2
	ASL A
	ASL A		; multiply by 4 (X is already multiplied by 2 here)
	CLC
	ADC #$40
	SEC
	SBC #01		; subtract by 1.
	STA $200,X
	; The "error code" will be the pattern.	
	PLA
	LSR A
	LSR A
	STA $201,X
	; The attributes will simply be: palette 1.
	LDA #1
	STA $202,X
	; and the X position
	TYA
	ASL A
	ASL A
	ASL A		; multiply by 8
	CLC
	ADC #$28
	STA $203,X
	INC <$10
	LDX <Copy_X2
	JMP AERROP_Next
AREROM_PrintFail:
	LDA [suitePointerList,X]	; read the result again to get the error code.
	LSR A	; shift error code into A
	LSR A
	ORA #$40	; to make it red in the table, ORA $40
	STA $2007
AERROP_Next:
	LDX <Copy_X
AERROP_Skip:
	INX                           ; increment X until X=MenuHeight.
	CPX <menuHeight
	BNE AREROM_PageColumnLoop2
	                              ; That was all the tests on page Y.
	INY                           ; Y++
	CPY #((EndTableTable - TableTable)/2) ; Compare Y with the total page count.
	BEQ AREROM_PageColumnLoopEnd    ; And loop if there are more pages to run.
	JMP AREROM_PageColumnLoop1
AREROM_PageColumnLoopEnd:
	LDA #0
	STA $2000	; keep NMI disabled, but set the increment mode back to 1.
	; and set up attributes for this table.
	JSR SetPPUADDRFromWord
	.byte $23, $D1
	LDX #0
AERROP_AttributeLoop:
	LDA AERROP_Attributes, X
	STA $2007
	INX
	CPX #22
	BNE AERROP_AttributeLoop

	; Let's print how many tests passed.
	JSR PrintText
	.word $2285
	.byte "Tests passed:", $FF
	;     "Tests passed: xyz / xyz"
	JSR SetPPUADDRFromWord
	.byte $22, $93
	LDA <PostAllPassTally
	JSR PrintByteDecimal_MinDigits
	LDA #$24
	LDX #$33
	STA $2007
	STX $2007
	STA $2007
	LDA <PostAllTestTally
	JSR PrintByteDecimal_MinDigits
	
	LDA <AllTestMenuTotalSkipped
	BEQ AERROP_NoneSkipped
	; Since we skipped some tests, let's print how many tests we skipped.
	JSR PrintText
	.word $22C5
	.byte "Tests skipped:", $FF
	JSR SetPPUADDRFromWord
	.byte $22, $D4
	LDA <AllTestMenuTotalSkipped
	JSR PrintByteDecimal_MinDigits
	
AERROP_NoneSkipped:
	; I'd like to also like to label each of these columns with a page number.
	JSR PrintText
	.word $206E
	.byte "Page", $FF
	JSR PrintText
	.word $20A6
	.byte "1234567891111111111222", $FF
	JSR PrintText
	.word $20CF
	.byte "0123456789012", $FF

	LDA #0
	STA <menuTabXPos

	JSR WaitForVBlank
	JSR SetUpAllTestMenuPalette
	
	LDA #$4C
	STA $700
	LDA #LOW(PressStartToContinue)
	STA $701
	LDA #HIGH(PressStartToContinue)
	STA $702
	
	JSR ResetScroll
	LDA #$08
	STA $2005
	LDA #$00
	STA $2005
	JSR WaitForVBlank
	JSR OAMDMAWithPage2
	JSR EnableRendering
	JSR EnableNMI                 ; And enable the MNI.
	RTS
;;;;;;;

AERROP_Attributes:
	.byte $CC, $FF, $FF, $FF, $FF, $FF, $00, $00
	.byte $CC, $FF, $FF, $FF, $FF, $FF, $00, $00
	.byte $0C, $0F, $0F, $0F, $0F, $0F
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	
PrintTestName:
	TXA
	PHA
	TYA
	PHA
	LDA #1
	STA <dontSetPointer
	LDA <menuCursorYPos
	BNE PTNSkipSuiteName
	LDY #0
	JSR SetUpSuitePointer
	LDA <suitePointer
	STA <AllTestMenuTestNameOffsetLo
	LDA <suitePointer+1
	STA <AllTestMenuTestNameOffsetHi
	JSR SkipSuiteName
PTNSkipSuiteName:
	LDA #$22
	STA <$03
	STA $2006
	LDA #$50
	STA <$04
	LDA <AllTestMenuTestNameOffsetLo
	STA <$0
	LDA <AllTestMenuTestNameOffsetHi
	STA <$1
	LDA #$40
	STA $2006	
	LDA #$24
	LDX #33
PrintTestNameLoop:
	STA $2007
	DEX
	BPL PrintTestNameLoop
	JSR PrintTextCentered
	JSR ResetScroll
	LDA <menuCursorYPos
	CMP <menuHeight
	BEQ SkipFindingNextName
FindNextName:
	JSR AddYToNameOffset
SkipFindingNextName:
	LDA #0
	STA <dontSetPointer
	PLA
	TAY
	PLA
	TAX
	RTS
;;;;;;;

AXYFS_IgnoreStackPointer:
	LDA $593
	CMP #$9B ; SHS *does* update the stack pointer.
	BEQ AXYFS_IgnoreStackPointer_Done
	CMP #$BB ; LAE *does* update the stack pointer.
	BEQ AXYFS_IgnoreStackPointer_Done
	LDA <Test_UnOp_SP
	STA <Test_UnOp_CPS
AXYFS_IgnoreStackPointer_Done:
	RTS

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;                 TESTS                   ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; I initially started writing tests at address $A000, but as I filled up more and more of the ROM, I needed to start using this space for tests too.
; This is a fairly odd test to appear earliest in the ROM. It's a specific possible path that can be taken during the "SHS" opcode test.

TEST_SHS_Behavior4_9B:
	LDA #$9B
	PHA	
	LDA <RunningAllTests
	BNE TEST_SHA_Behavior4_BNE2
	
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22D0
	.byte " SHS Behavior 4", $FF
	JSR PrintTextCentered
	.word $2350
	.byte "SHS magic = $", $FF
	TSX
	STX <Copy_SP
	LDA #$FF
	LDX #$00
	LDY #$60
	.byte $9B, $F0, $FE ; SHS $FEF0, Y
	LDX <Copy_SP
	TXS
	LDA <$50
	JSR PrintByte
	JSR ResetScrollAndWaitForVBlank
	JMP TEST_SHA_Behavior4

TEST_SHA_Behavior4_93:
	LDA #$93
	PHA	
	LDA <RunningAllTests
TEST_SHA_Behavior4_BNE2:
	BNE TEST_SHA_Behavior4_BNE
	
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22B0
	.byte " SHA Behavior 4", $FF
	JSR PrintTextCentered
	.word $2330
	.byte "SHA magic = $", $FF
	LDA #$F0
	STA <$60
	LDA #$FE
	STA <$61
	LDA #$FF
	LDX #$00
	LDY #$60
	.byte $93, $60; SHA ($0060), Y
	LDA <$50
	JSR PrintByte
	JMP TEST_SHA_Behavior4
	
TEST_SHA_Behavior4_9F:
	LDA #$9F
	PHA ; push the opcode. This just lets me re-use the upcoming code.
	LDA <RunningAllTests
TEST_SHA_Behavior4_BNE:
	BNE TEST_SHA_Behavior4
	
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22B0
	.byte " SHA Behavior 4", $FF
	
	JSR PrintTextCentered
	.word $2330
	.byte "SHA magic = $", $FF
	LDA #$FF
	LDX #$00
	LDY #$60
	.byte $9F, $F0, $FE ; SHA $FEF0, Y
	LDA <$50
	JSR PrintByte
		
TEST_SHA_Behavior4:
	JSR ResetScrollAndWaitForVBlank

	PLA
	JSR TEST_UnOp_Setup; Set the opcode
	; This is the fourth known way that the SHA instruction can behave, and it works like this:
	
	; Stable:
	; Write: A & H
	; Hi = Hi
	
	; Unstable:
	; Write: A & H
	; Hi = Hi & (A | X)
	
	; I'm re-using the code logic here for both SHA and SHS.
	; NOTE: The TEST_RunTest_AddrInitAXYFS subroutine will replace the target stack pointer with the initial stack pointer for SHA instructions.
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $0555
	.byte $FF
	.byte $FF, $FF, $00, (flag_i), $80
	.word $0555
	.byte $06
	.byte $FF, $FF, $00, (flag_i), $FF
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $1D60
	.byte $FF
	.byte $03, $FF, $00, (flag_i | flag_z), $5A
	.word $1D60
	.byte $02
	.byte $03, $FF, $00, (flag_i | flag_z), $03
	
	; Now to make the high byte go unstable.
	JSR TEST_RunTest_AddrInitAXYFS
	.word $1F50 ; $1E90 will be the operand.
	.byte $FF
	.byte $F0, $00, $80, (flag_i | flag_c | flag_z | flag_v), $FF
	.word $1050
	.byte $10
	.byte $F0, $00, $80, (flag_i | flag_c | flag_z | flag_v), $00
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $1F50 ; $1E90 will be the operand.
	.byte $FF
	.byte $50, $AF, $80, (flag_i | flag_c | flag_v), $67
	.word $1050
	.byte $FF
	.byte $50, $AF, $80, (flag_i | flag_c | flag_v), $00
	
	; And now to test if the value written is still ANDed with H if the cycle before the write had a DMA.
	PHA
	LDA #$20
	STA $0580
	LDA #Low(DMASync_50MinusACyclesRemaining)
	STA $0581
	LDA #High(DMASync_50MinusACyclesRemaining)
	STA $0582	
	LDA #$7
	STA <initialSubTest	; The following test will give error codes, 7, 8, 9, A, B, and C. Error code 7 is probably the only one that will show up.
	PLA
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $0568
	.byte $5A
	.byte $8F, $FF, $00, (flag_i), $40
	.word $0568
	.byte $8F	; H isn't part of the equation anymore.
	.byte $8F, $FF, $00, (flag_i), $8F
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $0568
	.byte $5A
	.byte $8F, $FF, $FF, (flag_i), $60
	.word $0568
	.byte $8F	; H isn't part of the equation anymore.
	.byte $8F, $FF, $FF, (flag_i), $8F
	
	;; END OF TEST ;;
	LDA #17	; Pass, "code 4"
	RTS
;;;;;;;
	
	
TEST_DMA_Plus_2002R:
	
	;;; Test 1 [DMA + $2002]: Verify SLO works. ;;;
	JSR TEST_SLO_1F
	LDX #1
	STX <ErrorCode
	CMP #1
	BNE FAIL_DMA_Plus_2002R
	INC <ErrorCode

	;;; Test 2 [DMA + $2002]: Verify the dummy reads during a DMC DMA can read from $2002 and clear the VBlank flag. ;;;
	
	LDX #0
	JSR WaitForVBlank
	LDA #$00
	STA $4017	; enable the frame counter IRQ, and use the 4-step mode.
	JSR Clockslide_30000 ; Wait for VBlank with the VBlank flag set.
	LDA #0
	.byte $1F
	.word $4015 ; SLO $4015, X
	; if this next cycle is a "put", A = $00. If this next cycle is a "get" A = $80.
	; if the next cycle is a "get", delay by 1 CPU cycle.
	BMI TEST_DMA_Plus_2002R_putSync ; either [(put), (get)] or [(get), (put), (get)]
TEST_DMA_Plus_2002R_putSync:        ; Either way, we are now synced with a put cycle.
	; We are now synced to a "put" cycle.
	; Enable the DMC DMA
	LDA #$10  ; [put] [get]
	STA $4015 ; [put] [get] [put] [get]
	LDA $2002 ; [3] [2] [1] [DMC DMA] [read from $2002, VBlank flag already cleared.]
	BMI TEST_DMA_Plus_2002R_RareBehavior ; If the VBlank flag was set, you fail the test.

	;; END OF TEST ;;
	JSR Test_DMA_Plus_2002_Cleanup
	JSR WaitForVBlank
	LDA <RunningAllTests
	BNE Test_DMA_Plus_2002_Res1
	JSR PrintTextCentered
	.word $2350
	.byte "Load DMA after 2 APU cycles", $FF
	JSR ResetScroll
Test_DMA_Plus_2002_Res1:
	LDA #5	; Success code 1
	RTS
;;;;;;;

FAIL_DMA_Plus_2002R:
	JSR Test_DMA_Plus_2002_Cleanup
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_DMA_Plus_2002R_RareBehavior:
	; Okay, so some very rare CPU revisions actually take an extra APU cycle for load DMAs, so I'm going to allow that behavior as well. Let's check for it.
	JSR WaitForVBlank
	LDA #$00
	STA $4017	; enable the frame counter IRQ, and use the 4-step mode.
	JSR Clockslide_30000 ; Wait for VBlank with the VBlank flag set.
	LDA #0
	.byte $1F
	.word $4015 ; SLO $4015, X
	; if this next cycle is a "put", A = $00. If this next cycle is a "get" A = $80.
	; if the next cycle is a "get", delay by 1 CPU cycle.
	BMI TEST_DMA_Plus_2002R__putSync ; either [(put), (get)] or [(get), (put), (get)]
TEST_DMA_Plus_2002R__putSync:        ; Either way, we are now synced with a put cycle.
	; We are now synced to a "put" cycle.
	; Enable the DMC DMA
	LDA #$10  ; [put] [get]
	STA $4015 ; [put] [get] [put] [get]
	NOP		  ; [5] [4]
	LDA $2002 ; [3] [2] [1] [DMC DMA] [read from $2002, VBlank flag already cleared.]
	BMI FAIL_DMA_Plus_2002R ; If the VBlank flag was set, you fail the test this time for real.
	
	;; END OF TEST ;;
Print_3APUCycleText:
	JSR Test_DMA_Plus_2002_Cleanup
	JSR WaitForVBlank
	LDA <RunningAllTests
	BNE Test_DMA_Plus_2002_Res2
	JSR PrintTextCentered
	.word $2350
	.byte "Load DMA after 3 APU cycles", $FF
	JSR ResetScroll
Test_DMA_Plus_2002_Res2:	
	LDA #9 ; Success code 2
	RTS
;;;;;;;


Test_DMA_Plus_2002_Cleanup:
	LDA #0
	STA $4015
	LDA #$40
	STA $4017
	RTS
;;;;;;;
	
FAIL_SuddenlyResizeSprite:
	JMP TEST_Fail
	
TEST_SuddenlyResizeSprite:

	;;; Test 1 [Suddenly Resize Sprite]: Verify Sprite Zero Hits behave properly. ;;;
	JSR VerifySpriteZeroHits
	BEQ FAIL_SuddenlyResizeSprite
	INC <ErrorCode

	;;; Test 2 [Suddenly Resize Sprite]: What happens if you write to $2001 during HBlank at *just* the right time to resize an 8px tall sprite to a 16px tall sprite? ;;;
	JSR PrintCHR               ; Clear the nametable byte set up by the previous error code.
	.word $2C21                ; ^
	.byte $24, $FF             ; ^
	
	JSR PrintCHR               ; Set up nametable
	.word $2C10                ; ^
	.byte $C6, $FF             ; ^
	
	JSR SetPPUADDRFromWord     ; Update t
	.byte $2C, $00             ; This is also needed for the sprite zero hit.
	
	; This test will need to set up sprite zero on the following scanline (prepare sprite zero information in OAM2) and disable rendering.
	; Then, after 8 to 15 scanlines, re-enable rendering just before H-Blank, and 
	JSR SetUpSpriteZero        ; Prepare sprite zero with the following values:
	.byte $00, $CE, $03, $80   ; $CE is empty, but $CF is a single pixel on scanline 4. This will become a 16px tall sprite.
	JSR Sync_ToLine0Dot1 ; 86 cycles until HBlank
	JSR Clockslide_100 ; 7 cycles until it's safe to disable rendering
	LDA #0             ; 5 cycles until it's safe.
	NOP                ; 3 cycles until it's safe.
	STA $2001          ; Disable rendering!
	
	; At this moment, we're ready for a sprite zero hit on the next rendered scanline.
	; Additionally, OAM2 contains $00, $E2, $03, and $80.
	
	; re-enable rendering at the start of H-Blank, scanline 14.
	; Since we're at the end of HBlank scanline 0, we have 14 full scanlines - 1 HBlank to go.
	; We've got approx. 4710 ppu cycles until we're ready, or 1570 CPU cycles.
	
	JSR ClockslideFromWord
	.word 1558
	
	LDA #$18            ; 10 cycles to go
	LDX #$23            ; 8 cycles to go
	STA $2001           ; 4 cycles to go
	STX $2000           ; 0 cycles to go
	
	; In theory, a sprite zero hit will occur next scanline now.
	
	JSR WaitForVBLSpriteZeroHit; Wait for vblank and load A with $2002.6
	BEQ FAIL_SuddenlyResizeSprite
	INC <ErrorCode
	
	;;; Test 3 [Suddenly Resize Sprite]: What if we do the same thing as the previous test, but enable the 16px sprite mode AFTER sprite zero is added to the shift registers? ;;;

	JSR Sync_ToLine0Dot1 ; 86 cycles until HBlank
	JSR Clockslide_100 ; 7 cycles until it's safe to disable rendering
	LDA #0             ; 5 cycles until it's safe.
	NOP                ; 3 cycles until it's safe.
	STA $2001          ; Disable rendering!
	
	; At this moment, we're ready for a sprite zero hit on the next rendered scanline.
	; Additionally, OAM2 contains $00, $E2, $03, and $80.
	
	; re-enable rendering at the start of H-Blank, scanline 14.
	; Since we're at the end of HBlank scanline 0, we have 14 full scanlines - 1 HBlank to go.
	; We've got approx. 4710 ppu cycles until we're ready, or 1570 CPU cycles.
	
	JSR ClockslideFromWord
	.word 1564
	LDA #$18            ; 4 cycles to go
	LDX #$23            ; 2 cycles to go
	STA $2001           ; -2 cycles to go
	STX $2000           ; -6 cycles to go
	
	; In theory, a sprite zero hit will NOT occur next scanline now.
	
	JSR WaitForVBLSpriteZeroHit; Wait for vblank and load A with $2002.6
	BNE FAIL2_SuddenlyResizeSprite
	INC <ErrorCode
	
	;;; Test 4 [Suddenly Resize Sprite]: What about going from a 16px tall sprite that was detected on this scanline, and setting PPUCTRL to use 8px tall sprites? ;;;
	
	JSR PrintCHR               ; Clear the nametable byte set up by the previous error code.
	.word $2C10                ; ^
	.byte $24, $FF             ; ^
	
	JSR PrintCHR               ; Set up nametable
	.word $2C50                ; ^
	.byte $C0, $FF             ; ^
	
	JSR SetPPUADDRFromWord     ; Update t
	.byte $2C, $00             ; This is also needed for the sprite zero hit
	LDA #0
	STA $2005
	STA $2005
	
	JSR Sync_ToLine0Dot1 ; 1791 cycles to go
	JSR ClockslideFromWord
	.word 1785
	LDA #3               ; 4 cycles to go
	STA $2000            ; 0 cycles to go

	; In theory, a sprite zero hit will NOT occur next scanline.
	
	JSR WaitForVBLSpriteZeroHit; Wait for vblank and load A with $2002.6
	BNE FAIL2_SuddenlyResizeSprite
	INC <ErrorCode

	;;; Test 5 [Suddenly Resize Sprite]: What if we do the same thing as the previous test, but disable the 16px sprite mode AFTER sprite zero is added to the shift registers? ;;;
	LDA #$23
	STA $2000
	JSR Sync_ToLine0Dot1 ; 1791 cycles to go
	JSR ClockslideFromWord
	.word 1791           ; 0 cycles to go
	LDA #3               ; -2 cycles to go
	STA $2000            ; -6 cycles to go

	; In theory, a sprite zero hit will occur next scanline.
	
	JSR WaitForVBLSpriteZeroHit; Wait for vblank and load A with $2002.6
	BEQ FAIL2_SuddenlyResizeSprite
	
	;; END OF TEST ;;

	LDA #1
	RTS
;;;;;;;

FAIL2_SuddenlyResizeSprite:
	JMP TEST_Fail
	
TEST_Rendering2007Read:
	
	;;; Test 1 [$2007 Read w/ Rendering]: verify sprite zero hits real quick... ;;;

	JSR VerifySpriteZeroHits
	BEQ FAIL2_SuddenlyResizeSprite
	INC <ErrorCode
	
	;;; Test 2 [$2007 Read w/ Rendering]: If you read from address $2007 while rendering is enabled, the v register gets incremented in an unusual way. Let's test for it! ;;;

	; The previous test already sets up the nametable for this next test.
	; Let's begin by setting sprite zero to be one scanline higher up than it was in the previous test.
	JSR SetUpSpriteZero        ; Prepare sprite zero with the following values:
	.byte $04, $C0, $03, $08   ; Single dot on scanline 4, X = 08
	
	JSR PrintCHR
	.word $2C01                ; Single dot to overlap the sprite. (we're intentionally hitting this one)
	.byte $E4, $FF             ; This will trigger the sprite zero hit.	
	JSR ResetScroll_2C00
	
	JSR WaitForVBlank
	JSR OAMDMAWithPage2
	
	; We don't need the most precise timing for this.
	; Simply read from $2007 at some point on a visible scanline.
	
	JSR Clockslide_2000
	LDA $2007 ; this is what we are testing for. What happens to v?
	; The correct answer is, v+= $1001
	JSR ClockslideFromWord
	.word 26352 ; wait until vblank. (without the potential for vblank suppression)
	LDA $2002
	AND #$40
	BEQ FAIL2_SuddenlyResizeSprite ; if the was no sprite zero hit, fail the test.
	
	;; END OF TEST ;;

	LDA #1
	RTS
;;;;;;;

FAIL_BranchDummyRead:
	JMP TEST_Fail

TEST_BranchDummyRead:

	JSR DisableRendering

	;;; Test 1 [Branch Dummy Reads]: (prerequisite) verify RAM mirroring. ;;;
	LDA #$60
	STA $7F2  ; Write to $7F2.
	LDX $1FF2 ; Read from $1FF2, a mirror of $7F2.
	CPX #$60
	BNE FAIL_BranchDummyRead ; If the mirror doesn't match, abort!
	INC <ErrorCode
	
	;;; Test 2 [Branch Dummy Reads]: (prerequisite) verify ppu IO open bus. ;;;
	LDA #$90
	STA $2002 ; Write to PPU IO bus.
	LDX $2000 ; Read from ppu IO bus.
	CPX #$90
	BNE FAIL_BranchDummyRead ; If the value read doesn't match the value written, abort!
	LDA $2002 ; verify that bits 0 through 4 are open bus:
	AND #$1F ; Mask away bits 5, 6, and 7.
	CMP #$10
	BNE FAIL_BranchDummyRead ; If the value read doesn't match the expected value, abort!
	LDA #$5A
	JSR SetPPUReadBufferToA
	LDA $2007
	TXA ; just make sure A isn't the correct answer before we read from $2000. I can imagine an incredibly wrong implementation of open bus simply not changing A, and somehow making it this far.
	LDA $2000
	CMP #$5A
	BNE FAIL_BranchDummyRead ; If the value read doesn't match the expected value, abort!
	INC <ErrorCode

	;;; Test 3 [Branch Dummy Reads]: (prerequisite) verify address $2004 behavior. ;;;
	; Pre revision G PPUs behave differently, so we want this to work on either case.
	; Let's just make sure we read either OAMDATA or PPU IO Open bus.
	LDA #$60
	STA $200
	
	JSR WaitForVBlank
	JSR Clockslide_29780 ; Set the vblank flag. (This will hopefully persist until we JSR to $2000 in the next test.
	
	JSR OAMDMAWithPage2 ; OAM DMA
	STA $2002	
	LDX $2004 ; OAM[0] = $60.
	CMP #2
	BEQ BranchDummyRead_RevE
	CPX #$60
FAIL_BranchDummyRead_BNE:
	BNE FAIL_BranchDummyRead ; If OAMDATA isn't working, abort!
BranchDummyRead_RevE:
	INC <ErrorCode
	
	;;; Test 4 [Branch Dummy Reads]: Verify the first dummy read on a branch ;;;
	; Branches work like this:
	; 1. [Read opcode]
	; 2. [read operand]
	; 3. [dummy read the byte after the operand]
	; 4. [dummy read the temporary location of the PC before correcting the high byte]
	
	; Let's begin by verifying the dummy read on cycle 3.
	; Verifying this dummy read is harder than verifying the dummy read on cycle 4.
	; If cycle 3 was on PPUSTATUS, then the following cycle is forced to read from PPUSTATUS.
	; - Since both the opcode and operand are using the ppu bus, they must match. Since all branch opcodes end in $0, the destination from the branch will end up on $xxx2.
	; - If branching backwards, $20x2 will be read on cycle 4.
	; - If branching forwards, $20x2 will be the opcode for the next instruction.
	; Luckily, the PPU runs faster than the CPU, so we know for sure that the second consecutive read will have the vblank flag cleared. (But only if the dummy read exists.)
	; So failing this test will run opcode %1--10000, while passing would run %0--10000.
	; If we leave the sprite overflow and sprite zero flags cleared, then we form a BPL on pass, BCC on fail.
	; BPL will take us to $2024, reading $60 from OAMDATA (RTS)
	; BCC will take us to $1FA4...

	LDA #$E6 ; INC Zero Page opcode
	STA $1FA4
	LDA #$50
	STA $1FA5
	LDA #$60
	STA $1FA6 ; A=60. RTS
	; $1FA4 now reads: INC <$50, RTS

	
	JSR SetPPUReadBufferToA ; For a revision E or earlier ppu.
	
	LDA #$10
	STA $2002; update PPU bus with $10 (opcode for BPL)
	JSR $2000; jump to PPU registers.
	; $2000: (opcode: $10 = BPL)
	; $2001: (operand: $10. BPL $2012)
	; $2002: (Dummy read. Update PCL. PC = $2012. End of instruction.)
	; $2012: (BPL $2024)
	; $2024: (opcode: $60 = RTS)
	
	; Or, if this is a pre revision G PPU...
	; $2000: (opcode: $10 = BPL)
	; $2001: (operand: $10. BPL $2012)
	; $2002: (Dummy read. Update PCL. PC = $2012. End of instruction.)
	; $2012: (BPL $2024)
	; $2024: (BPL $2036)
	; $2036: (BPL $2098) ($2037 = $60)
	; $2098: (opcode: $60 = RTS)	
	
	LDA <$50 ; If you failed the test, then you would have executed INC <$50 at $1FA4.
	BNE FAIL_BranchDummyRead_BNE
	INC <ErrorCode
	
	;;; Test 5 [Branch Dummy Reads]: Verify the second dummy read on a branch ;;;
	; This one is much easier to test for. Simply BCC at $1FFF to $1FF2.

	; There is already an RTS opcode at $1FF2, from error code 1.
	
	JSR WaitForVBlank
	JSR Clockslide_29780 ; Set the vblank flag.
	LDA #$90
	STA $1FFF ; Set address $1FFF to be the opcode for BCC.
	LDA #$F1
	STA $2002 ; Set the PPU IO bus to $0F. (The operand needed for the BCC.)
	CLC ; We're about to run a BCC instruction at $1FFF, so let's clear the carry flag.
	JSR $1FFF ; Jump to $1FFF to run the test.
	; $1FFF: (opcode: $90 = BCC)
	; $2000: (operand: $F1. BCC $1FF2)
	; $2001: (Dummy Read. Update PCL. PC = $20F2.)
	; $20F2: (Dummy Read. Update PCH. PC = $1FF2. End of instruction.)
	; $1FF2: (opcode: $60 = RTS)
	LDA $2002 ; read PPUSTATUS
	AND #$80  ; Keep only the vblank flag.
	BNE FAIL_BranchDummyRead_BNE ; If the vblank flag was still set, fail the test.
	;; END OF TEST ;;

	LDA #1
	RTS
;;;;;;;

TEST_2002FlagTiming:
	;;; Test 1 [$2002 Flag Timing]: Verify the timing in which the sprite zero and sprite overflow flags are cleared. ;;;	
	
	; Just so you are aware, all the flags are cleared on dot 1 of the pre-render line.
	; This is a fact.
	
	; The vblank flag is cleared on the same ppu cycle as the sprite zero and overflow flags.
	; It's true.
	
	; If you are failing this test, you might be inclined to scoot the sprite flags over, so they get cleared on dot 0, but that's not the proper solution.
	; Here's what's going on:
	
	; Reads from $2002 will latch the state of the vblank flag at the beginning of the read (when M2 goes high),
	; but the sprite flags are not latched, so the value you get back is the state of the sprite flags at the end of the read. (when M2 goes low)
	; On a revision G CPU, M2 has a duty cycle of 15/24, meaning that there are 7.5 master clock cycles between M2 going high and M2 going low.
	; In other words, the sprite flags are read approximately 1.875 PPU cycles after the vblank flag is read.
	
	; That is why you will see in the results, the vblank flag appears to be cleared later.
	
	JSR InitializeSpriteX
	.byte $80, $FE, $00, $80
	
	INX
	BNE TEST_2002FlagTiming
	DEC $200 ; make sprite zero one scanline earlier.
	; okay, now every object will be drawn at Y=$00, X=$80
	JSR DisableRendering
	JSR ClearNametable2_With24 ; Nametable 2 is polluted from other tests. Since it gets drawn during this test, let's clear it first.
	
	JSR PrintCHR
	.word $2E10
	.byte $FE, $FF

	JSR SetPPUADDRFromWord
	.byte $2C, $00
	; Now the background is set up for the test.
	JSR Sync_ToLine0Dot1
	
	; we are on dot 1 of scanline 0
	; The plan:
	; Enable rendering on dot 320 of scanline 0. (ignore the fact that it's already enabled. this is for future loops.)
	; Stall until the flags get cleared on the pre-render line.
	; Disable rendering on the pre-render line so we skip the even/odd dot issue.
	; Re-Enable rendering on dot 320 of scanline 0.
	JSR Clockslide_100Minus12
	NOP
	NOP
	NOP
	LDA <$00
	LDX #0
TEST_2002FlagTimingLoop:
	LDA #$18
	NOP
	STA $2001 ; rendering enabled on dot 321 of scanline 0. (this first time this is ran, at least.)
	JSR ReadFrom2002WithExactTiming ; I'm re-using the logic for this elsewhere, so I made it a subroutine to save bytes.
	TYA
	AND #$E0
	STA <$6C, X ; store test results.
	LDA <$00
	INX
	CPX #$4
	BNE TEST_2002FlagTimingLoop
	
	LDX #0
TEST_2002FCT_CheckAnswerLoop:
	LDA <$6C, X
	CMP TEST_2002FCT_AnswerKey, X
	BNE TEST_2002FCT_CheckAltAnswer
	INX
	CPX #4
	BNE TEST_2002FCT_CheckAnswerLoop
	JMP TEST_2002FCT_Pass
	
TEST_2002FCT_CheckAltAnswer:
	LDX #0
TEST_2002FCT_CheckAltAnswerLoop:
	LDA <$6C, X
	CMP TEST_2002FCT_AltAnswerKey, X
	BNE TEST_2002FCT_Fail
	INX
	CPX #4
	BNE TEST_2002FCT_CheckAltAnswerLoop
	
TEST_2002FCT_Pass:
	INC <ErrorCode

	;;; Test 2 [$2002 Flag Timing]: Verify the timing in which the sprite zero and sprite overflow flags are set. ;;;	

	JSR Test_2002_FlagSet_RunTest

	; evaluate the $2002 flag timing test results.
	
	; sanitize the results.
	LDX #8
TEST_2002FCT_Sanitize:
	LDA <$50, X
	AND #$E0
	STA <$50, X
	DEX
	BNE TEST_2002FCT_Sanitize
	
	
	LDA <$53 ; This byte should be $00
	BNE TEST_2002FCT_Fail
	LDA <$54  ; This byte should be $00 or $40, depending on clock alignment. (alignments 0 and 1 are $00, alignments 2 and 3 are $40)
	BEQ TEST_2002FCT_Next
	CMP #$40
	BNE TEST_2002FCT_Fail
TEST_2002FCT_Next:
	LDA <$55 ; This byte should be $60
	CMP #$60
	BNE TEST_2002FCT_Fail

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_2002FCT_Fail:
	JMP TEST_Fail

TEST_2002FCT_AnswerKey:
	.byte $E0, $E0, $80, $00
TEST_2002FCT_AltAnswerKey:
	.byte $E0, $80, $80, $00


Test_2002_FlagSet_RunTest:

	JSR Test_2004_Stress_Delay ; just re-use this.
	JSR Clockslide_42
	LDX #1
	
Test_2002_FlagSet_Loop:
	; And the test begins.
	; the LDA instruction starts a bit early, but the read cycle will END on dot 0.
	LDA $2002 ; dot 0.
	STA <$50, X
	JSR Clockslide_200
	JSR Clockslide_50
	INX
	CPX #8
	BEQ TEST_2002_FlagSet_DataComplete
	; Since we're not disabling rendering for extended periods, OAM Decay is not a threat!
	; We are current on scanline 130, dot 101 + Y
	; so VBlank is in 37409 ppu cycles, or 12469.66 ppu cycles.

	JSR ClockslideFromWord
	.word 13000
	; I went a little overboard. We are now on scanline 244, dot 227 + Y
	LDA #0
	STA $2001 ; disable rendering.
	
	LDA #$2C
	STA $2006
	LDA #0
	STA $2006
	; We want to re-enable this as close to scanline 0, dot 320 as possible.
	; in other words, we have exactly 2071 CPU cycles until we want to re-enable rendering.
	JSR ClockslideFromWord
	.word 2054
	; 5 cycles to go.
	LDA #$18 ; 3 cycles to go
	STA $2001 ; cool.
	; okay, now scanline $80 dot 1 is 14438 CPU cycles away,
	JSR ClockslideFromWord
	.word 14436
	JMP Test_2002_FlagSet_Loop

TEST_2002_FlagSet_DataComplete:
	RTS
;;;;;;;	

ReadFrom2002WithExactTiming:
	; stall for 29550 cycles.
	JSR ClockslideFromWord
	.word 29550

	LDY $2002 ; The first time this runs, we're reading from $2002 on scanline 260, dot 339. And each time this runs, the read will be one dot later.
	; Okay, now we're at dot 0 of the pre-render line (the first time this runs)
	; Now we need to disable rendering before the end of the scanline.
	; Let's aim for dot 320 to avoid any potential corruption.
	LDA #0
	JSR Clockslide_100
	NOP
	STA $2001
	; and we re-enable rendering exactly one scanline from now.
	JSR Clockslide_50
	JSR Clockslide_31
	RTS
;;;;;;;

Test_2004_SpecificStallsForRenderingStuff:
	; All this math was at one point not inside a subroutine. So for the most part, the numbers in the comments are likely off by 6 CPU cycles.
	JSR ClockslideFromWord
	.word 13000
	; I went a little overboard. We are now on scanline 244, dot 227 + Y
	LDA #0
	STA $2001 ; disable rendering.
	; We want to re-enable this as close to scanline 0, dot 320 as possible.
	; in other words, we have exactly 2071 CPU cycles until we want to re-enable rendering.
	JSR ClockslideFromWord
	.word 2060
	; 5 cycles to go.
	LDA #$10 ; 3 cycles to go
	STA $2001 ; cool.
	; okay, now scanline $80 dot 1 is 14438 CPU cycles away,
	JSR ClockslideFromWord
	.word 14424
	RTS

Test_2004_Stress_Delay:
	JSR Sync_ToSpriteFlagsClearing ; You probably want to read the comments inside this subroutine.
	; In case you didn't read those comments, we're aiming for the END of the CPU read occurring on specific dots here.
	; The data from address $2004 can change mid-read, and it's the value at the end of the read that we care about. Not the value at the start.
	; See TEST_2002FlagTiming for more info.
	
	; We should now be synced, such that the next read will end on on scanline 5, dot 231
	; let's enable rendering on dot 320.
	JSR Clockslide_25
	LDA #$18  ; + 2
	STA $2001 ; + 3 + 1
	
	; let's wait for, say, scanline $80.
	; we need to wait for exactly 13874 CPU cycles.
	; But we also want the first read from $2004 to END on dot 0, so let's actually stall for 13870 cycles.
	JSR ClockslideFromWord
	.word 13862
	RTS

Test_2004_Stress_RunTest:

	JSR Test_2004_Stress_Delay
	
	LDY #1
	
TEST_2004_StressLoop:

	; And the test begins.
	; the LDA instruction starts a bit early, but the read cycle will END on dot 0.
	LDA $2004 ; dot 0.
	STA <$50
	LDA $2004 ; dot 21.
	STA <$51
	LDA $2004 ; dot 42.
	STA <$52
	LDA $2004 ; dot 63.
	STA <$53
	LDA $2004 ; dot 84.
	STA <$54
	LDA $2004 ; dot 105.
	STA <$55
	LDA $2004 ; dot 126.
	STA <$56
	LDA $2004 ; dot 147.
	STA <$57
	LDA $2004 ; dot 168.
	STA <$58
	LDA $2004 ; dot 189.
	STA <$59
	LDA $2004 ; dot 210.
	STA <$5A
	LDA $2004 ; dot 231.
	STA <$5B
	LDA $2004 ; dot 252.
	STA <$5C
	LDA $2004 ; dot 273.
	STA <$5D
	LDA $2004 ; dot 294.
	STA <$5E
	LDA $2004 ; dot 315.
	STA <$5F
	LDA $2004 ; dot 336.
	STA <$60
	
	; Okay, we now have the data, let's organize it properly.
	
	DEY
	
	LDA <$50
	STA $500+0,Y
	LDA <$51
	STA $500+21,Y
	LDA <$52
	STA $500+42,Y
	LDA <$53
	STA $500+63,Y
	LDA <$54
	STA $500+84,Y
	LDA <$55
	STA $500+105,Y
	LDA <$56
	STA $500+126,Y
	LDA <$57
	STA $500+147,Y
	LDA <$58
	STA $500+168,Y
	LDA <$59
	STA $500+189,Y
	LDA <$5A
	STA $500+210,Y
	LDA <$5B
	STA $500+231,Y
	LDA <$5C
	STA $500+252,Y
	LDA <$5D
	STA $500+273,Y
	LDA <$5E
	STA $500+294,Y
	LDA <$5F
	STA $500+315,Y
	LDA <$60
	STA $500+336,Y
	
	INY
	INY
	CPY #22
	BEQ TEST_2004_Stress_DataComplete
	; Since we're not disabling rendering for extended periods, OAM Decay is not a threat!
	; We are currently on scanline 130, dot 101 + Y
	; so VBlank is in 37409 ppu cycles, or 12469.66 ppu cycles.
	JSR Test_2004_SpecificStallsForRenderingStuff	
	LDA <$00 ; stall for 5 more cycles
	NOP      ; ^
	JMP TEST_2004_StressLoop

TEST_2004_Stress_DataComplete:
	; Real quick, let's do this one more time, just to get the dot that would land right before dot 0 of the target scanline. (in case we're misaligned due to CPU/PPU clock alignment junk.)
	JSR Test_2004_SpecificStallsForRenderingStuff
	JSR ClockslideFromWord
	.word 273
	JSR Test_2004_SpecificStallsForRenderingStuff
	JSR ClockslideFromWord
	.word 272
	JSR Test_2004_SpecificStallsForRenderingStuff	
	LDA $2004
	STA $7FF ; Hold on to this for later, in case we're on cpu/ppu clock alignment 1.
	RTS
;;;;;;;

Print_PreRevGBehavior:
	JSR DisableRendering
	JSR PrintTextCentered
	.word $2350
	.byte "Pre revision G PPU behavior!", $FF
	RTS
;;;;;;;

Stress2004_RevE:
	; Revision G PPUs added the ability to read from Palette RAM.
	; In order to prevent Pre-Revision-G PPUs from "failing" the test, we exit early.
	; However, we will write on screen that we didn't actually finish the test.
	LDA <RunningAllTests
	BNE Stress2004_RevE_SkipMSG
	JSR Print_PreRevGBehavior
	JSR PrintTextCentered
	.word $2370
	.byte "This test requires rev G / later", $FF
Stress2004_RevE_SkipMSG:
	LDA #$FF ; Mark this test to be skipped.
	RTS
;;;;;;;

TEST_2004_Stress:

	;;; Test 1 [$2004 Stress Test]: Pre test to make sure the emulator won't crash  ;;;

	LDA <result_VblankSync_PreTest
	BEQ FAIL_2004_Stress
	INC <ErrorCode


	; Verify revision G PPU behavior
	LDX #1
	LDA #5
	STX $2003
	STA $2004
	STX $2003
	LDA $2004
	CMP #1
	BEQ Stress2004_RevE
	JSR DisableRendering
	JSR ClearNametable2_With24
	LDY #$FF
	TYA
	; So here's the scoop.
	; I'm going to prepare OAM with the values $FF through $00.
	; Then, we're going to read from $2004 on every single dot of a chosen scanline. (across several frames)
	; This test expects your PPU timing to be perfect.
	
TEST_2004_Stress_Prep:
	; Start by preparing OAM.
	STA $200, X
	DEY
	TYA
	INX
	BNE TEST_2004_Stress_Prep

	;;; Test 2 [$2004 Stress Test]: Reads from $2004 return the OAM Buffer. Let's verify the OAM Buffer is correct on every ppu cycle of a scanline ;;;
	; OAM is set up with the following pattern: $FF to $00 descending.
	; This will result in less than 8 objects on the target scanline, so the OAM address will overflow.

	JSR Test_2004_Stress_RunTest  ; Run the test with OAM set up as $FF, $FE, $FD... $01, $00.
	JSR TEST_2004_Stress_Evaluate ; Evaluate the data.
	.word Test_2004_Stress_AnswerKey1 ; using this answer key.
	BEQ FAIL_2004_Stress 
	
	INC <ErrorCode
	;;; Test 3 [$2004 Stress Test]: Reads from $2004 return the OAM Buffer. Let's verify the OAM Buffer is correct on every ppu cycle of a scanline ;;;
	; OAM is set up with the following pattern: 8 objects in range, then $00 to $BF ascending.
	; Since there will be 8 objects on the target scanline, we will see the glitchy OAM ADDR increment behavior.
	
	LDX #0
TEST_2004_Stress_Prep2:
	; prepare OAM with the more interesting data. (this one starts with 8 objects in range...)
	LDA Test_2004_Stress_OAM, X
	STA $200, X
	INX
	CPX #32
	BNE TEST_2004_Stress_Prep2
	; and the remaining $C0 bytes of OAM will just be $00 to $BF incrementing.
	LDY #0
TEST_2004_Stress_Prep3:
	TYA
	STA $200, X
	INY
	INX
	BNE TEST_2004_Stress_Prep3
	
	JSR Test_2004_Stress_RunTest  ; Run the test with OAM set up as $FF, $FE, $FD... $01, $00.
	JSR TEST_2004_Stress_Evaluate ; Evaluate the data.
	.word Test_2004_Stress_AnswerKey2 ; using this answer key.
	BEQ FAIL_2004_Stress 

	;; END OF TEST ;;

	LDA #1
	RTS
;;;;;;;



FAIL_2004_Stress:
	STX <$20
	STY <$21

	JMP TEST_Fail


Test_2004_Stress_ShiftBy1:
	; Alignment 1 is off-by-one, so let's shift everything over by 1 byte.
	
	LDA #$06
	STA <$1
	LDA #$54
	STA <$0
	
	LDY #0
Test_2004_Stress_ShiftBy1_Loop:
	LDA [$0000], Y
	INY
	STA [$0000], Y
	DEY
	DEC <$00
	LDA <$00
	CMP #$FF
	BNE Test_2004_Stress_ShiftBy1_Loop
	DEC <$01
	LDA <$01
	CMP #$04
	BNE Test_2004_Stress_ShiftBy1_Loop
	LDA $7FF ; This is where we stored the result of scanline 79, dot 340.
	STA $500	
	INC <$6F ; this address is visible in the debug screen, and it's nice to know if we shifted everything.
	RTS
;;;;;;;	

TEST_2004_Stress_Evaluate:

	; so here's the deal. We need to verify 341 bytes.
	; Here are the bytes:
	; 7F FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
    ; FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
    ; FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
    ; FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
    ; FF FF FF FB FB F7 F7 F3 F3 EF EF EB EB E7 E7 E3 
    ; E3 DF DF DB DB D7 D7 D3 D3 CF CF CB CB C7 C7 C3 
    ; C3 BF BF BB BB B7 B7 B3 B3 AF AF AB AB A7 A7 A3 
    ; A3 9F 9F 9B 9B 97 97 93 93 8F 8F 8B 8B 87 87 83 
    ; 83 7F 7F 7E 7E 61 61 7C 7C 7B 7B 7A 7A 61 61 78 
    ; 78 77 77 73 73 6F 6F 6B 6B 67 67 63 63 5F 5F 5B 
    ; 5B 57 57 53 53 4F 4F 4B 4B 47 47 43 43 3F 3F 3B 
    ; 3B 37 37 33 33 2F 2F 2B 2B 27 27 23 23 1F 1F 1B 
    ; 1B 17 17 13 13 0F 0F 0B 0B 07 07 03 03 FF 03 FB 
    ; 03 F7 03 F3 03 EF 03 EB 03 E7 03 E3 03 DF 03 DB 
    ; 03 D7 03 D3 03 CF 03 CB 03 C7 03 C3 03 BF 03 BB 
    ; 03 B7 03 B3 03 AF 03 AB 03 A7 03 A3 03 9F 03 9B 
    ; 03 7F 7E 61 7C 7C 7C 7C 7C 7B 7A 61 78 78 78 78 
    ; 78 03 FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
    ; FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
    ; FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
    ; FF 7F 7F 7F 7F 7F 7F 7F 7F 7F 7F 7F 7F 7F 7F 7F 
    ; 7F 7F 7F 7F 7F 
	
	; Oh- and apparently on a single cpu/ppu clock alignment, the whole thing is shifted by one byte and full of random bit flips, but uh- I'll worry about that later.

	; Anyway, looking at that data there, you'll see the following pattern:
	; 1.) 1 instance of $7F (index 0 into OAM2 from the previous scanline results.)
	; 2.) 64 instances of $FF (OAM2 is initialized to $FF during this time, so that's the value read.)
	; 3.) reads from OAM, where we get 2 cycles per object, starting at $FF and making it's way to $83 before the pattern is broken.
	; 4.) The bytes 7F 7F 7E 7E 61 61 7C 7C 7B 7B 7A 7A 61 61 78 78 are also reads from OAM. These 8 bytes in a row are all in-range of the scanline we read from.
	; 5.) reads from OAM, where we get 2 cycles per object, starting at $77 and making it's way to $03 before the pattern is broken.
	; 6.) The PPU continues reading from OAM, but reads from OAM2[OAM2Address] every other cycle. The pattern is the same as section 3, but with $03's every other byte until $9B
	; 7.) Sprite loading reads 4 bytes from OAM2, with the fourth byte read a total of 5 times. 7F 7E 61 7C 7C 7C 7C 7C 7B 7A 61 78 78 78 78 78.
	; 8.) one instance of $03 (the final value written to OAM2.) followed by one potentially corrupted instance of $FF.
	; 9.) 46 instances of $FF. (the remaining bytes in OAM2.)
	; 10.) 20 instances of $7F. (index 0 into OAM2.)
	
	; Then we run a more interesting arrangement of OAM: see Test_2004_Stress_OAM
	; 7F FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
	; FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
	; FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
	; FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF 
	; FF 80 80 00 00 00 00 FF FF 7F 7F 01 01 20 20 EE 
	; EE 7E 7E 02 02 40 40 DD DD 7D 7D 03 03 60 60 CC 
	; CC 7C 7C 04 04 80 80 BB BB 7B 7B 05 05 A0 A0 AA 
	; AA 7A 7A 06 06 C0 C0 99 99 79 79 07 07 E0 E0 88 
	; 88 00 80 05 80 02 80 0F 80 10 80 15 80 02 80 1F 
	; 80 20 80 25 80 22 80 2F 80 30 80 35 80 22 80 3F 
	; 80 40 80 45 80 42 80 4F 80 50 80 55 80 42 80 5F 
	; 80 60 80 65 80 62 80 6F 80 70 80 75 80 62 80 7F 
	; 80 80 80 81 80 82 80 80 80 84 80 88 80 8C 80 90 
	; 80 94 80 98 80 9C 80 A0 80 A4 80 A8 80 AC 80 B0 
	; 80 B4 80 B8 80 BC 80 C0 80 C4 80 C8 80 CC 80 D0 
	; 80 D4 80 D8 80 DC 80 80 80 7F 80 7E 80 7D 80 7C 
	; 80 80 00 00 FF FF FF FF FF 7F 01 20 EE EE EE EE 
	; EE 7E 02 40 DD DD DD DD DD 7D 03 60 CC CC CC CC 
	; CC 7C 04 80 BB BB BB BB BB 7B 05 A0 AA AA AA AA 
	; AA 7A 06 C0 99 99 99 99 99 79 07 E0 88 88 88 88 
	; 88 80 80 80 80 80 80 80 80 80 80 80 80 80 80 80 
	; 80 80 80 80 80

	; Like the other table, this could be off by one due to a clock alignment.
	
	; Anyway, looking at that data there, you'll see the following pattern:
	; 1.) 1 instance of $78 (index 0 into OAM2 from the previous scanline results.)
	; 2.) 64 instances of $FF (OAM2 is initialized to $FF during this time, so that's the value read.)
	; 3.) reads from OAM, where the object is in-range. This continues for 64 ppu cycles.
	; 4.) Alternating reads from Primary and Secondary OAM. (Secondary OAM Address = $00) You'll notice the primary OAMADDR incrementing in an unusual way. (x0, x5, xA, xF. NOTE: the xA shows up as x2 since attribute bits are missing.) 
	; 5.) An object at Y position of $7F is found in range. Read from primary OAM, but continue reading from secondary OAM.
	; 6.) Alternating reads from Primary and Secondary OAM. (Secondary OAM Address = $00) You'll notice the primary OAMADDR incrementing like normal. This continues until Sprite Fetch.
	; 7.) Sprite loading reads 4 bytes from OAM2, with the fourth byte read a total of 5 times, like before.
	; 8.) 20 instances of $80. (index 0 into OAM2.)
	
	JSR CopyReturnAddressToByte0 ; Grab the answer key you want to use.
	LDY #0                       ;
	LDA [$0000],Y                ;
	STA <$60                     ;
	INY                          ;
	LDA [$0000],Y                ;
	STA <$61                     ;
	INY                          ; Y++, so when we run FixRTS we increment the return address by 2.
	JSR FixRTS                   ; Fix the return address.

	CLV                                 ; I'll set the overflow flag if we needed to shift the results over...
	LDY #0                              ;
	LDA $500, Y                         ; The results might be off-by-one due to clock alignment alignment.
	CMP #$FF                            ; Let's see if it is.
	BNE TEST_2004_Stress_Eval_DontShift ; If not, skip ahead.
	JSR Test_2004_Stress_ShiftBy1       ; Shift the entire table of results over to the right a single byte. Increment address $6F to indicate we did this.
	LDA #$40
	STA <$00
	BIT <$00                            ; Set the overflow flag to indicate we had to shift everything over.
TEST_2004_Stress_Eval_DontShift:
	LDA [$0060], Y                      ; Load the first byte of the answer key.
	STA <$50                            ; use address $50 as a copy of the previously read value.
	
TEST_2004_Stress_Eval1_Loop1:            ; Check the first 256 bytes of the results.
	LDA $500, Y                          ; Load the data from the test results.
	BVC TEST_2004_S_Eval1_NoBitFlips     ; There could be bit flips in the results on the alignment that had everything shifted over.
	                                     ; There can be bit flips here, but the bits are only ever flipping from 1 to 0.
	LDA [$0060], Y                       ; Load the expected result.
	EOR #$FF                             ; Flip all the bits.
	AND $500, Y                          ; bitwise AND with the value read.
    BNE TEST_2004_Stress_Eval1_Fail      ; Bit flips can ONLY result in bits going from 1 to 0, so if we have anything in the result here, then you are wrong.
	BEQ TEST_2004_Stress_Eval1_Continue  ; Skip ahead
                                         ;
TEST_2004_S_Eval1_NoBitFlips:            ; If we know there aren't bit flips in the data, then just compare with the answer key.
	CMP [$0060], Y                       ;
	BNE TEST_2004_Stress_Eval1_Fail      ;
TEST_2004_Stress_Eval1_Continue:         ;
	LDA [$0060], Y                       ; Load the expected result.
	STA <$50                             ; Update the byte that stores the previously read value.
	INY                                  ;
	BNE TEST_2004_Stress_Eval1_Loop1     ;
	
	INC <$61 ; Increment the high byte of the pointer.
	
TEST_2004_Stress_Eval1_Loop2:                ; Check the next 85 bytes of the results.
	LDA $600, Y                              ; Load the data from the test results.
	BVC TEST_2004_S_Eval1_2NoBitFlips        ; There could be bit flips in the results on the alignment that had everything shifted over.
	                                         ; There can be bit flips here, but the bits are only ever flipping from 1 to 0.
	LDA [$0060], Y                           ; Load the expected result.
	EOR #$FF                                 ; Flip all the bits.
	AND $600, Y                              ; bitwise AND with the value read.
    BNE TEST_2004_Stress_Eval1_Fail          ; Bit flips can ONLY result in bits going from 1 to 0, so if we have anything in the result here, then you are wrong.
	BEQ TEST_2004_Stress_Eval1_2Continue     ; Skip ahead
                                             ;
TEST_2004_S_Eval1_2NoBitFlips:               ; If we know there aren't bit flips in the data, then just compare with the answer key.
	CMP [$0060], Y                           ;
	BNE TEST_2004_Stress_Eval1_Fail          ;
TEST_2004_Stress_Eval1_2Continue:            ;
	LDA [$0060], Y                           ; Load the expected result.
	STA <$50                                 ; Update the byte that stores the previously read value.
	INY                                      ;
	CPY #85                                  ; Check until address $341
	BNE TEST_2004_Stress_Eval1_Loop2         ;
	
	LDA #1
	RTS
;;;;;;;
	
	
	
TEST_2004_Stress_Eval1_Fail:
	LDA #0
	RTS
;;;;;;;
	

Test_2004_Stress_OAM:
	.byte $80, $00, $00, $FF
	.byte $7F, $01, $20, $EE
	.byte $7E, $02, $40, $DD
	.byte $7D, $03, $60, $CC
	.byte $7C, $04, $80, $BB
	.byte $7B, $05, $A0, $AA
	.byte $7A, $06, $C0, $99
	.byte $79, $07, $E0, $88

Test_2004_Stress_AnswerKey1:
	.byte $7F, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FB, $FB, $F7, $F7, $F3, $F3, $EF, $EF, $EB, $EB, $E7, $E7, $E3
	.byte $E3, $DF, $DF, $DB, $DB, $D7, $D7, $D3, $D3, $CF, $CF, $CB, $CB, $C7, $C7, $C3
	.byte $C3, $BF, $BF, $BB, $BB, $B7, $B7, $B3, $B3, $AF, $AF, $AB, $AB, $A7, $A7, $A3
	.byte $A3, $9F, $9F, $9B, $9B, $97, $97, $93, $93, $8F, $8F, $8B, $8B, $87, $87, $83
	.byte $83, $7F, $7F, $7E, $7E, $61, $61, $7C, $7C, $7B, $7B, $7A, $7A, $61, $61, $78
	.byte $78, $77, $77, $73, $73, $6F, $6F, $6B, $6B, $67, $67, $63, $63, $5F, $5F, $5B
	.byte $5B, $57, $57, $53, $53, $4F, $4F, $4B, $4B, $47, $47, $43, $43, $3F, $3F, $3B
	.byte $3B, $37, $37, $33, $33, $2F, $2F, $2B, $2B, $27, $27, $23, $23, $1F, $1F, $1B
	.byte $1B, $17, $17, $13, $13, $0F, $0F, $0B, $0B, $07, $07, $03, $03, $FF, $03, $FB
	.byte $03, $F7, $03, $F3, $03, $EF, $03, $EB, $03, $E7, $03, $E3, $03, $DF, $03, $DB
	.byte $03, $D7, $03, $D3, $03, $CF, $03, $CB, $03, $C7, $03, $C3, $03, $BF, $03, $BB
	.byte $03, $B7, $03, $B3, $03, $AF, $03, $AB, $03, $A7, $03, $A3, $03, $9F, $03, $9B
	.byte $03, $7F, $7E, $61, $7C, $7C, $7C, $7C, $7C, $7B, $7A, $61, $78, $78, $78, $78
	.byte $78, $03, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F
	.byte $7F, $7F, $7F, $7F, $7F

Test_2004_Stress_AnswerKey2:
	.byte $7F, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $80, $80, $00, $00, $00, $00, $FF, $FF, $7F, $7F, $01, $01, $20, $20, $EE
	.byte $EE, $7E, $7E, $02, $02, $40, $40, $DD, $DD, $7D, $7D, $03, $03, $60, $60, $CC
	.byte $CC, $7C, $7C, $04, $04, $80, $80, $BB, $BB, $7B, $7B, $05, $05, $A0, $A0, $AA
	.byte $AA, $7A, $7A, $06, $06, $C0, $C0, $99, $99, $79, $79, $07, $07, $E0, $E0, $88
	.byte $88, $00, $80, $05, $80, $02, $80, $0F, $80, $10, $80, $15, $80, $02, $80, $1F
	.byte $80, $20, $80, $25, $80, $22, $80, $2F, $80, $30, $80, $35, $80, $22, $80, $3F
	.byte $80, $40, $80, $45, $80, $42, $80, $4F, $80, $50, $80, $55, $80, $42, $80, $5F
	.byte $80, $60, $80, $65, $80, $62, $80, $6F, $80, $70, $80, $75, $80, $62, $80, $7F
	.byte $80, $80, $80, $81, $80, $82, $80, $80, $80, $84, $80, $88, $80, $8C, $80, $90
	.byte $80, $94, $80, $98, $80, $9C, $80, $A0, $80, $A4, $80, $A8, $80, $AC, $80, $B0
	.byte $80, $B4, $80, $B8, $80, $BC, $80, $C0, $80, $C4, $80, $C8, $80, $CC, $80, $D0
	.byte $80, $D4, $80, $D8, $80, $DC, $80, $80, $80, $7F, $80, $7E, $80, $7D, $80, $7C
	.byte $80, $80, $00, $00, $FF, $FF, $FF, $FF, $FF, $7F, $01, $20, $EE, $EE, $EE, $EE
	.byte $EE, $7E, $02, $40, $DD, $DD, $DD, $DD, $DD, $7D, $03, $60, $CC, $CC, $CC, $CC
	.byte $CC, $7C, $04, $80, $BB, $BB, $BB, $BB, $BB, $7B, $05, $A0, $AA, $AA, $AA, $AA
	.byte $AA, $7A, $06, $C0, $99, $99, $99, $99, $99, $79, $07, $E0, $88, $88, $88, $88
	.byte $88, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
	.byte $80, $80, $80, $80, $80, $80

TEST_2007Stress_Fail:
	JMP TEST_Fail

TEST_2007_Stress:

	;;; Test 1 [$2007 Stress Test]: Pre test to make sure the emulator won't crash  ;;;

	LDA <result_VblankSync_PreTest
	BEQ TEST_2007Stress_Fail ; just re-use this fail case.
	INC <ErrorCode

	; With that taken care of, let's run some preparations

	; clear nametable 2.
	JSR DisableRendering
	JSR ClearNametable2

	; Write 00 01 02 03... from $2C00 through $2FFF
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDX #0
	LDY #4
TEST_2007StressTest_Loop1:
	STX $2007
	INX
	BNE TEST_2007StressTest_Loop1
	DEY
	BNE TEST_2007StressTest_Loop1 
	
	; sync to dot 0, then delay a bit so the loop occurs at the right time.
	JSR Sync_ToLine0Dot1
	; Wait until VBlank
	LDX #0
	STX $2001
	; 2 cpu cycles have passed.
	JSR ClockslideFromWord ; 
	.word 29780+28000-5
	JSR ClockslideFromWord ; 
	.word 29781-540
	
	; OAM Might have decayed, since we disabled rendering for a couple frames. Let's run an OAM DMA, and sync everything up.
	LDA #0
	LDX #0
	.byte $1F
	.word $4015 ; SLO $4015, X
	; if this next cycle is a "get", A = $00. If this next cycle is a "put" A = $80.
	; if the write to $4014 is on a "get" cycle, then there's a 1 cycle delay.
	PHA
	LDA #2
	STA $4014
	PLA
	BMI TEST_2007StressTest_Loop2	
	; Reset v
TEST_2007StressTest_Loop2:
	JSR TEST_2007StressTest_TimingLoop
	
	LDA #$08
	STA $2001
	
	JSR Clockslide_50
	JSR Clockslide_36
	
	LDA $2007   ; read on dot 0. Repeat this every 29781 cpu cycles. (This test runs on scanline 1)
	LDA #0      ;
	STA $2001   ; Disable rendering
	LDA $2007   ; Read the contents of the buffer.
	STA $500, X ; Store in RAM to be evaluated later.
	
	INX
	BEQ TEST_2007StressTest_Cont  ; if X overflowed, we need to start storing data at $600 instead.
	
	JSR ClockslideFromWord        ; Wait for 27866 CPU cycles.
	.word 27866
	JMP TEST_2007StressTest_Loop2 ; And loop.
TEST_2007StressTest_Cont:
	JSR ClockslideFromWord
	.word 27866+2
TEST_2007StressTest_Loop3:
	JSR TEST_2007StressTest_TimingLoop
	LDA #$08
	STA $2001
	
	JSR Clockslide_50
	JSR Clockslide_36
	
	LDA $2007 ; read on dot 0. Repeat this every 29781 cpu cycles.
	LDA #0
	STA $2001
	LDA $2007 ;Read the contents of the buffer.
	STA $600, X
	
	INX
	CPX #341-256
	BEQ TEST_2007StressTest_Exit
	
	JSR ClockslideFromWord
	.word 27866-2
	JMP TEST_2007StressTest_Loop3 
TEST_2007StressTest_Exit:

	;;; Test 2 [$2007 Stress Test]: What data goes into the PPU Read Buffer if we read from $2007 in the middle of a visible scanline? ;;;

	; Okay, let's talk about this test.
	
	; Here's what the above loop was doing:
	; Read from $2007 on every dot of a visible scanline. This sets up the PPU Read Buffer. Then we read from $2007 to get the buffer contents, and store it at $500 + i
	; But what's *actually* going on when reading from $2007? What goes into the PPU Read Buffer? Let's talk about how the PPU performs reads from memory, and what's going on with the PPU DATA State Machine.

	; It all begins with one important piece of information: The PPU reuses 8 pins both as the data bus and the lower 8 pins of the address bus.
	; Reads with the PPU take 2 cycles:
	; - cycle 1 will set up the 8-bit address latch. This will be used at the low byte of the address to read from.
	; - cycle 2 will read from memory. The address it reads from will be the high byte of the PPU's address bus with the low byte being the 8-bit address latch that was set up last cycle.
	
	; Let's ignore address $2007 for now and just think about the cadence in which the PPU reads during visible scanlines. We have the background fetch, and the sprite fetch to consider:
	; on dot 1, the address latch is set up. (The address bus is set up to read from the nametable)
	; on dot 2, the PPU reads from the nametable.
	; on dot 3, the address latch is set up. (The address bus is set up to read from the attribute table)
	; on dot 4, the PPU reads from the attribute table.
	; on dot 5, the address latch is set up. (The address bus is set up by the Pattern Address Register)
	; on dot 6, the PPU reads from the pattern table.
	; on dot 7, the address latch is set up. (The address bus is set up by the Pattern Address Register)
	; on dot 8, the PPU reads from the pattern table.
	; on dot 9, the address latch is set up. (The address bus is set up to read from the nametable)
	; on dot 10, the PPU reads from the nametable.
	; ...
	; this exact same pattern continues even into HBlank, as the sprite fetch is doing the same thing.
	; on dot 257, the address latch is set up. (The address bus is set up to read from the nametable)
	; on dot 258, the PPU reads from the nametable.
	; on dot 259, the address latch is set up. (The address bus is set up to read from the nametable)
	; on dot 260, the PPU reads from the nametable.
	; on dot 261, the address latch is set up. (The address bus is set up by the Pattern Address Register)
	; on dot 262, the PPU reads from the pattern table.
	; on dot 263, the address latch is set up. (The address bus is set up by the Pattern Address Register)
	; on dot 264, the PPU reads from the pattern table.
	; on dot 265, the address latch is set up. (The address bus is set up to read from the nametable)
	; on dot 266, the PPU reads from the nametable.
	; ...
	; Once sprite fetch is over, the pattern continues reading for the background yet again, but the final few dots of a scanline are a bit interesting:
	; on dot 337, the address latch is set up. (The address bus is set up to read from the nametable)
	; on dot 338, the PPU reads from the nametable.
	; on dot 339, the address latch is set up. (The address bus is set up to read from the nametable)
	; on dot 340, the PPU reads from the attribute table.
	; on dot 0, the address latch is set up. (The address bus is set up by the Pattern Address Register)

	; So every single PPU cycle is either setting up the address + latch, or reading from memory!
	
	; This also applies to reads from address $2007.
	; Let's assume we're in vertical blank, or forced blank, so the read cadence of the background/sprite fetch isn't occurring.
	; When you read from address $2007, you read the value of the PPU Read Buffer.
	; Once the M2 line of the CPU goes low, the read has ended. At the moment the read ends, the PPU DATA State machine begins.
	; - Keep in mind, the PPU clock could be high or low at the moment the state machine begins.
	; - For the purposes of the following lines, when I say "One PPU cycle after the state machine begins", I mean the PPU clock must go low then high again after the state machine begins. 
	;   - If the state machine begins while the clock is low, you need to wait for it to go high (now the state machine begins), then low, then high again, and now it's one ppu cycle after the state machine began.
	; One PPU cycle after the state machine begins, the address latch is set up. (The address bus is set up using the value of the v register)
	; Two PPU cycles after the state machine begins, the state machine is effectively "idle". Neither setting up the address, nor reading.
	; Three PPU cycles after the state machine begins, read from memory. This read will update the PPU Read Buffer.
	
	; Keep in mind, reading from memory does not include Palette RAM. Palette RAM is internal to the PPU, so the address/data bus will just read from the cartridge or the nametable for the value used for the PPU Read Buffer.
	
	; So with this information in mind, what happens if you read $2007 in the middle of a visible scanline?
	; Well, it all depends on exactly when the read ends, since that's what starts the PPU DATA State Machine.
	
	; NOTE: The PPU Read Cadence takes two cycles per read, but the State Machine takes three!
	; This will always result in at least one read being affected by simultaneously setting up the Octal Latch (using the lower 8 bits as the address bus) and reading from memory (using the lower 8 bits as a data bus).
	; In fact, this will always result in at least one unstable fetch for the read cadence, but depending on how it lines up, the read for the state machine can be stable or unstable.
	
	;;; Unstable Read Cadence, Stable Read Buffer ;;;
	; Let's say the read ends on dot 0, while the ppu clock is low. (one half cycle before dot 1) Here's what happens next.
	; on dot 1, the state machine hasn't started yet. The read cadence sets "ALE", and the address bus is updated.
	; on dot 2, we have a problem. Both "ALE" (from the state machine) and "Read" (from the read cadence) are true. This results in an analogue feedback loop, which will affect the read from the nametable.
	; on dot 3, the state machine is idle, but the read cadence once again sets up the address bus.
	; on dot 4, the "Read" line is synced between the read cadence and the state machine, so the value read from the attribute table will also go into the Read Buffer.
	
	;;; Unstable Read Cadence, Unstable Read Buffer ;;;
	; Let's say the read ends on dot 0, while the ppu clock is high. (two half cycles before dot 1) Here's what happens next.
	; on dot 1, "ALE" is set by both the read cadence, and the state machine. The address bus would normally be set up with v due to the PPU DATA State Machine, but in reality, the background fetch takes priority, so the address bus + latch are set up using the address for the nametable read.
	; on dot 2, the nametable fetch occurs just fine. The state machine is idle.
	; on dot 3, we have a problem. Both "ALE" and "Read" are true. This results in an analogue feedback loop affecting the data read and the octal latch. The result of this read goes into the read buffer.
	; on dot 4, the Read Cadence also reads from an unstable address, since it uses the octal latch which was experiencing a feedback loop on the previous cycle.
	
	; So depending on how the read from the PPU DATA State Machine aligns with the PPU Background/Sprite fetch read cadence, the result going into the read buffer is either stable or unstable.
	; Naturally, we'll only be checking the results of the stable reads.

	;;;;;;;;;;;;;;;;;;;;;;;;;;
	; PPU DATA State Machine ;
	;;;;;;;;;;;;;;;;;;;;;;;;;;
	; Let's talk about ths PPU DATA state machine in extra detail, just to clear things up.
	; Reads and writes have their own state machines and they behave in pretty much the same way, but the timing of the outputs is different.
	;
	;
	;
	; Below, we have a circuit diagram of this state machine. If this is a lower level than you are used to, allow me to explain what's going on here.
	;
	; A┌─────┐
	;  │ NOR │Q
	; B└─────┘
	;
	; This is a NOR gate. If either input (A, B) is true, the output (Q) is false. You can think of this as `if(!(A || B))` or `if(!A && !B)`
	;
	;;;;;;;;;;;;;
	;
	;  ┌───────┐
	; E│       │Q
	;  │D_Latch│
	; D│   0   │/Q
	;  └───────┘
	;
	; This is a D Latch.
	; The E input enables the latch, while the D input is the value that gets stored.
	; For instance, if E is true, the output (Q) will be set the the value of D. Then if E is false, changing D does not change Q
	; /Q is the opposite of Q. So if Q is true, /Q is false.
	;
	; You will see in the diagram below that the "E input" for the D latch is driven by PPU_Clock or /PPU_Clock.
	; This means that on the first half of the PPU cycle (when the clock is high) the D input is recorded for some D Latches,
	; and on the second half of the PPU cycle (when the clock is low) the D input is recorded for the other D Latches.
	; You will also notice in the diagram below that the chain of D Latches is connected using their /Q output.
	;
	;;;;;;;;;;;
	;
	; R┌────┐Q
	;  │ SR │
	; S└────┘/Q
	;
	; This is an SR latch.
	; If S is ever true, then Q is set to be true.
	; If R is ever true, then Q is set to be false.
	; The SR latch will hold its state until either S or R are true. 
	; This means that S could be true for a very brief amount of time, and Q will be false until R is ever true.
	; At which point, Q will be true until S is ever true.
	;
	; If S and R are ever simultaneously true, both Q and /Q are false. This probably doesn't happen in the state machine though...
	;
	;;;;;;;;;;;;;;
	; $2007 read ;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;                                                                                                                                                  ;
	;                                                                                                                                                  ;
	;  PPU_Clock  ├────────────────────────┬───────────────────────────────┬───────────────────────────────┐                                           ;
	;                                      │                               │                               │                                           ;
	;  /PPU_Clock ├────────────────────────│───────────────┬───────────────│───────────────┐               │                                           ;
	;                                      │               │               │               │               │              /D_Latch2                    ;
	;                                      │               │               │             ┌─│───────────────│──────────────────────►┌─────┐             ;
	;                                      │               │               │             │ │               │                       │ NOR ├─────► ALE   ;
	;                                      │               │               │             │ │               │             ┌────────►└─────┘             ;
	;                                      │               │               │             │ │               │             │ D_Latch4                    ;
	;                                      │   ┌───────┐   │   ┌───────┐   │   ┌───────┐ │ │   ┌───────┐   │   ┌───────┐ │                             ;
	;                                      └──►│       │   └──►│       │   └──►│       ├┐│ └──►│       │   └──►│       ├─┘                             ;
	;  $2007_Read ├─┬───────────►┌─────┐       │D_Latch│       │D_Latch│       │D_Latch│││     │D_Latch│       │D_Latch│                               ;
	;               │            │ NOR ├──────►│   0   ├──────►│   1   ├──────►│   2   ├│┴────►│   3   ├───┬──►│   4   ├─┐                             ;
	;               │         ┌─►└─────┘       └───────┘       └───────┘       └───────┘│      └───────┘   │   └───────┘ │                             ;
	;               └─►┌────┬─┘                                                         │                  │             │/D_Latch4                    ;
	;                  │ SR │                                                           │                  │             └────────►┌─────┐             ;
	;               ┌─►└────┘                                                           │                  │                       │ NOR ├─────► Read  ;
	;               │                                                                   └──────────────────│──────────────────────►└─────┘             ;
	;               └──────────────────────────────────────────────────────────────────────────────────────┘               D_Latch2                    ;
	;                /D_Latch3                                                                                                                         ;
	;                                                                                                                                                  ;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;
	; PPU_Clock is high on the first half of a ppu cycle, and low on the second half.
	; /PPU_Clock is low on the first half of a ppu cycle, and high on the second half.
	; $2007_Read is high when the CPU is reading from address $2007 (or a mirror of address $2007) and remains high until the CPU read cycle ends. (M2 goes low.)
	;
	; NOTE: The SR latch by default is outputting true. (preventing the NOR gate from outputting true. $2007_Read will make the SR latch output false, and this NOR gate will need to wait for the read to end.
	;
	;
	; When ALE is high, the lower 8 bits of the address bus is set up with the lower 8 bits of v, and these 8 bits are also stored in an octal latch outside the PPU.
	; When Read is high, the PPU performs the read from memory.
	;
	; Here's a timeline of an LDA $2007, and how this affects the latches, ALE, and Read.
	;
	;┌──────┬───┬───┬───────┬───────┬───────┐
	;│ Time │ R │SR │Latches│  ALE  │ Read  │
	;├──────┼───┼───┼───────┼───────┼───────┤
	;│ d    │ 0 │ 1 │ 01010 │ false │ false │
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the opcode.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the opcode.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; M2 is low.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the low byte operand.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the low byte operand.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; M2 is low.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the high byte operand.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the high byte operand.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; M2 is low.
	;│ ...  │ 1 │ 0 │ 01010 │ false │ false │ ; The CPU is reading from $2007
	;│ t0.0 │ 1 │ 0 │ 01010 │ false │ false │ ; The CPU is reading from $2007
	;│ t0.1 │ 0 │ 0 │ 01010 │ false │ false │ ; M2 is low.
	;│ t1.0 │ 0 │ 0 │ 11010 │ false │ false │
	;│ t1.1 │ 0 │ 0 │ 10010 │ false │ false │
	;│ t2.0 │ 0 │ 0 │ 10110 │ true  │ false │ ; ALE is true.
	;│ t2.1 │ 0 │ 1 │ 10100 │ true  │ false │ ; ALE is (still) true.
	;│ t3.0 │ 0 │ 1 │ 00101 │ false │ false │
	;│ t3.1 │ 0 │ 1 │ 01101 │ false │ false │
	;│ t4.0 │ 0 │ 1 │ 01001 │ false │ true  │ ; Read is true.
	;│ t4.1 │ 0 │ 1 │ 01011 │ false │ true  │ ; Read is (still) true.
	;│ t5.0 │ 0 │ 1 │ 01010 │ false │ false │
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │
	;└──────┴───┴───┴───────┴───────┴───────┘
	; Time is how many cycles have passed since the end of the CPU Read cycle.
	; - d just shows the default state of all these latches, and outputs.
	; tn.0 is the first half of the PPU cycle when the clock is high. (PPU_Clock)
	; tn.1 is the second half of the PPU cycle when the clock is low. (/PPU_Clock)
	; t0.1 will be the half-cycle in which the CPU stops reading from $2007.
	;
	; R is the state of $2007_Read.
	;
	; SR is the state of the Q output of the SR latch.
	;
	; Latches shows the state of the Q output for all 5 D_Latches.
	; - In this table, the leftmost bit is "D_Latch 0", and the rightmost bit is "D_Latch 4"
	; - NOTE: All these latches are connected to each other using the /Q output! This means that "D_Latch n+1" will be latched with the opposite value of "D_Latch n"
	;
	; You can see from the output that ALE is true for two half-cycles, the state machine is idle for two half-cycles, then Read is true for two half-cycles.
	;
	;
	; Currently, writes to $2007 aren't a part of this test, but while I'm here...
	;
	;;;;;;;;;;;;;;;
	; $2007 write ;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;                                                                                                                                                  ;
	;                                                                                                                                                  ;
	;  PPU_Clock  ├────────────────────────┬───────────────────────────────┬───────────────────────────────┐                                           ;
	;                                      │                               │                               │                                           ;
	;  /PPU_Clock ├────────────────────────│───────────────┬───────────────│───────────────┐               │                                           ;
	;                                      │               │               │               │               │              /D_Latch2                    ;
	;                                      │               │               │             ┌─│───────────────│──────────────────────►┌─────┐             ;
	;                                      │               │               │             │ │               │                       │ NOR ├─────► ALE   ;
	;                                      │               │               │             │ │               │             ┌────────►└─────┘             ;
	;                                      │               │               │             │ │               │             │ D_Latch4                    ;
	;                                      │   ┌───────┐   │   ┌───────┐   │   ┌───────┐ │ │   ┌───────┐   │   ┌───────┐ │                             ;
	;                                      └──►│       │   └──►│       │   └──►│       │ │ └──►│       ├─┐ └──►│       ├─┘                             ;
	; $2007_Write ├─┬───────────►┌─────┐       │D_Latch│       │D_Latch│       │D_Latch│ │     │D_Latch│ │     │D_Latch│                               ;
	;               │            │ NOR ├──────►│   0   ├──────►│   1   ├───┬──►│   2   ├─┴────►│   3   ├─│─┬──►│   4   │                               ;
	;               │         ┌─►└─────┘       └───────┘       └───────┘   │   └───────┘       └───────┘ │ │   └───────┘                               ;
	;               └─►┌────┬─┘                                            │                             │ │               D_Latch3                    ;
	;                  │ SR │                                              │                             └─│──────────────────────►┌─────┐             ;
	;               ┌─►└────┘                                              │                               │                       │ NOR ├─────► Write ;
	;               │                                                      └───────────────────────────────│──────────────────────►└─────┘             ;
	;               └──────────────────────────────────────────────────────────────────────────────────────┘              /D_Latch1                    ;
	;                /D_Latch3                                                                                                                         ;
	;                                                                                                                                                  ;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;
	; PPU_Clock is high on the first half of a ppu cycle, and low on the second half.
	; /PPU_Clock is low on the first half of a ppu cycle, and high on the second half.
	; $2007_Write is high when the CPU is writing to address $2007 (or a mirror of address $2007) and remains high until the CPU write cycle ends. (M2 goes low.)
	;
	; When ALE is high, the lower 8 bits of the address bus is set up with the lower 8 bits of v, and these 8 bits are also stored in an octal latch outside the PPU.
	; When Write is high, the PPU performs the write to memory.
	;	- NOTE: for simplicity, I am omitting a detail of "Write" where this line is suppressed during a write to Palette RAM.
	;
	; Here's a timeline of an STA $2007, and how this affects the latches, ALE, and Write.
	;
	;┌──────┬───┬───┬───────┬───────┬───────┐
	;│ Time │ W │SR │Latches│  ALE  │ Write │
	;├──────┼───┼───┼───────┼───────┼───────┤
	;│ d    │ 0 │ 1 │ 01010 │ false │ false │
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the opcode.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the opcode.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; M2 is low.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the low byte operand.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the low byte operand.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; M2 is low.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the high byte operand.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; The CPU is reading the high byte operand.
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │ ; M2 is low.
	;│ ...  │ 1 │ 0 │ 01010 │ false │ false │ ; The CPU is writing to $2007
	;│ t0.0 │ 1 │ 0 │ 01010 │ false │ false │ ; The CPU is writing to $2007
	;│ t0.1 │ 0 │ 0 │ 01010 │ false │ false │ ; M2 is low.
	;│ t1.0 │ 0 │ 0 │ 11010 │ false │ false │
	;│ t1.1 │ 0 │ 0 │ 10010 │ false │ false │
	;│ t2.0 │ 0 │ 0 │ 10110 │ true  │ false │ ; ALE is true
	;│ t2.1 │ 0 │ 1 │ 10100 │ true  │ false │ ; ALE is (still) true
	;│ t3.0 │ 0 │ 1 │ 00101 │ false │ false │
	;│ t3.1 │ 0 │ 1 │ 01101 │ false │ true  │ ; Write is true
	;│ t4.0 │ 0 │ 1 │ 01001 │ false │ true  │ ; Write is (still) true.
	;│ t4.1 │ 0 │ 1 │ 01011 │ false │ false │
	;│ t5.0 │ 0 │ 1 │ 01010 │ false │ false │
	;│ ...  │ 0 │ 1 │ 01010 │ false │ false │
	;└──────┴───┴───┴───────┴───────┴───────┘
	; Time is how many cycles have passed since the end of the CPU Write cycle.
	; - d just shows the default state of all these latches, and outputs.
	; tn.0 is the first half of the PPU cycle when the clock is high. (PPU_Clock)
	; tn.1 is the second half of the PPU cycle when the clock is low. (/PPU_Clock)
	; t0.1 will be the half-cycle in which the CPU stops writing to $2007.
	;
	; W is the state of $2007_Write.
	;
	; SR is the state of the Q output of the SR latch.
	;
	; Latches shows the state of the Q output for all 5 D_Latches.
	; - In this table, the leftmost bit is "D_Latch 0", and the rightmost bit is "D_Latch 4"
	; - NOTE: All these latches are connected to each other using the /Q output! This means that "D_Latch n+1" will be latched with the opposite value of "D_Latch n"
	;
	; You can see from the output that ALE is true for two half-cycles, the state machine is idle for one half-cycle, then Write is true for two half-cycles.
	
	; All of that to say, every ppu cycle will alternate from stable to unstable (and why), and now we can talk about the results of this test.
	
	; - Key -	
	; NT : Nametable Fetch
	; AT : Attribute Table Fetch
	; PL : Pattern Table Fetch (Low bit plane)
	; PH : Patten Table Fetch (High bit plane)
	;
	; Keep in mind, half the bytes are affected by analogue behavior and are displayed a ?? since they could be *anything*.
	;
	;           NT    AT*   PL    PH    NT    AT*   PL    PH   	
	; $500:  ?? 02 ?? C0 ?? 46 ?? 46 ?? 03 ?? C0 ?? 06 ?? 06 ; Background fetch
	; $510:  ?? 04 ?? C1 ?? 6C ?? 6C ?? 05 ?? C1 ?? 60 ?? 60 ; Background fetch
	; $520:  ?? 06 ?? C1 ?? 60 ?? 60 ?? 07 ?? C1 ?? 06 ?? 06 ; Background fetch
	; $530:  ?? 08 ?? C2 ?? 66 ?? 66 ?? 09 ?? C2 ?? 66 ?? 66 ; Background fetch
	; $540:  ?? 0A ?? C2 ?? 24 ?? 24 ?? 0B ?? C2 ?? 66 ?? 66 ; Background fetch
	; $550:  ?? 0C ?? C3 ?? 66 ?? 66 ?? 0D ?? C3 ?? 64 ?? 64 ; Background fetch
	; $560:  ?? 0E ?? C3 ?? 60 ?? 60 ?? 0F ?? C3 ?? 60 ?? 60 ; Background fetch
	; $570:  ?? 10 ?? C4 ?? 66 ?? 66 ?? 11 ?? C4 ?? 66 ?? 66 ; Background fetch
	; $580:  ?? 12 ?? C4 ?? 18 ?? 18 ?? 13 ?? C4 ?? 0C ?? 0C ; Background fetch
	; $590:  ?? 14 ?? C5 ?? 6C ?? 6C ?? 15 ?? C5 ?? 60 ?? 60 ; Background fetch
	; $5A0:  ?? 16 ?? C5 ?? 76 ?? 76 ?? 17 ?? C5 ?? 72 ?? 72 ; Background fetch
	; $5B0:  ?? 18 ?? C6 ?? 66 ?? 66 ?? 19 ?? C6 ?? 7C ?? 7C ; Background fetch
	; $5C0:  ?? 1A ?? C6 ?? 3C ?? 3C ?? 1B ?? C6 ?? 7C ?? 7C ; Background fetch
	; $5D0:  ?? 1C ?? C7 ?? 3C ?? 3C ?? 1D ?? C7 ?? 7E ?? 7E ; Background fetch
	; $5E0:  ?? 1E ?? C7 ?? 66 ?? 66 ?? 1F ?? C7 ?? 66 ?? 66 ; Background fetch
	; $5F0:  ?? 00 ?? C0 ?? 3C ?? 3C ?? 01 ?? C0 ?? 18 ?? 18 ; Background fetch
	; $600:  ?? 02 ?? 00 ?? FF ?? FF ?? 00 ?? 00 ?? FF ?? FF ; Sprite fetch
	; $610:  ?? 00 ?? 00 ?? FF ?? FF ?? 00 ?? 00 ?? FF ?? FF ; Sprite fetch
	; $620:  ?? 00 ?? 00 ?? FF ?? FF ?? 00 ?? 00 ?? FF ?? FF ; Sprite fetch
	; $630:  ?? 00 ?? 00 ?? FF ?? FF ?? 00 ?? 00 ?? FF ?? FF ; Sprite fetch
	; $640:  ?? 00 ?? C0 ?? 66 ?? 66 ?? 01 ?? C0 ?? 38 ?? 38 ; Background fetch
	; $650:  ?? 02 ?? 02 ??                                  ; Dummy Background fetch
	; * During "Sprite Fetch" and the "Dummy Background Fetch", the AT reads are NT reads.
	
	; A console with a 2C05-99 PPU has been seen to have unstable attribute fetches sometimes, assumed to be clock alignment related.
	;	- For better or worse, I'm considering that situation a "fail", and looking for stable attribute fetches for this test.

	; The answer key below only includes the non-?? bytes.
	
	; As an example, let's look at the first 8 bytes:
	; ?? 02 ?? C0 ?? 46 ?? 46
	; Well... let's look at the stable bytes, at least.
	
	; This is the exact result of the background fetch reads.
	; $02: we read a value of $02 from the address on the nametable.       (Address $2C02)
	; $C0: we read a value of $C0 from the address on the attribute table. (Address $2FC0)
	; $46: we read a value of $46 from the address on the pattern table.   (Address $0022)
	; $46: we read a value of $46 from the address on the pattern table.   (Address $002A)

	;;;;;;;;;;;;;;;;;;;
	; COMMON MISTAKES ;
	;;;;;;;;;;;;;;;;;;;
	; The PPU Read Buffer should be set up 4 ppu cycles after the CPU Read to $2007 ends. Read up on the PPU DATA State Machine, as mentioned above.
	; Sprite fetch should not be performing attribute table fetches, rather it should perform two nametable fetches in a row.
	; The "Dummy Background Fetch" phase should not be performing attribute table fetches, rather it should perform two nametable fetches in a row, and the first cycle of a pattern fetch.
	; The dummy nametable fetch on dot 257 should be reading from the OLD value of v before the v register is "horizontally reset".
	;;;;;;;;;;;;;;;;;;;

	; Honestly, this test is a lot less intimidating than it could be, since I cannot require the analogue behavior to behave in a specific way.
	; As an added challenge, run this test on a console you own, then try and make your emulator match for all the remaining reads!
	
	; Anyway, this entire test could be off by a cycle due to CPU/PPU Clock alignments. 
	; Remember how if the ppu clock is low when the read from $2007 ends, then you pretty much need to wait an entire extra cycle for the state machine to work? 
	; Wow! Now we know the cause of the alignment-specific behavior for this test!
	
	; If you are looking at all of this glossy-eyed due to the 360 lines of comments and are hoping for somebody to simplify this, allow me to answer those prayers.
	;;;;;;;;;;;;;;;;;;;;;;
	; SIMPLE EXPLANATION ;
	;;;;;;;;;;;;;;;;;;;;;;
	; There's a slight delay between the read from $2007 and the PPU Read Buffer getting updated.
	; If this buffer is updated when rendering is enabled (outside of VBlank), then the PPU was already reading stuff, so the contents of the buffer are whatever was already being read.
	; For instance, if the background Nametable fetch reads $02 on the same cycle the PPU Read Buffer is supposed to be updated, then $02 goes into the buffer.
	; This test will read from $2007 on every cycle of a visible scanline, and store the result in RAM from $500 through $654
	
	; Check if the entire thing is off by a byte.
	LDA $503
	CMP #$C0                           ; Address $503 is consistently $C0, and the neighboring bytes are NOT $C0, even with analogue behavior (as far as I can tell.)
	BEQ TEST_2007StressTest_RotateSkip ; Otherwise, if we don't need to shift all the data, just skip ahead to evaluate it.
	
	LDA $502
	CMP #$C0                           ; Address $502 is correct, but $503 wasn't, then we were off by one. Just fix that real quick...
	BNE TEST_2007StressTest_Fail       ; Otherwise, then the data was wrong (and it wasn't off by one address) so fail the test.
	
	LDA $654                           ; Store the final byte at $7FF
	STA $7FF                           ; We're reusing the Test_2004_Stress_ShiftBy1 routine, which copies address $7FF into $500.
	JSR Test_2004_Stress_ShiftBy1      ; and shift it all aver!
	
TEST_2007StressTest_RotateSkip:        ; Now let's check every other byte of the recorded data.
	LDX #0                             ; X will track the index into the answer key. (The key only has the stable bytes.)
	LDY #0                             ; Y will be the index into the resulting data from $500 through $654
TEST_2007StressTest_EvalLoop1:
	TYA                                ; Check if Y&1 == 0.
	AND #$01                           ; We need to skip all the bytes where this condition is true, since those are the unstable reads.
	BEQ TEST_2007StressTest_EvalSkip1  ; Skip ahead if needed.
	TXA                                ; Otherwise, check if we're reading from $500, X or from $600, X. If X >= $80 then we're reading from $600, X.
	BMI TEST_2007StressTest_Eval600
	LDA $500, Y	                       ; Read from the resulting data.
	JMP TEST_2007StressTest_EvalMerge  ; jump ahead
TEST_2007StressTest_Eval600:
	LDA $600, Y                        ; Read from the resulting data.
TEST_2007StressTest_EvalMerge:
	CMP TEST_2007StressTest_Key, X     ; Compare with the answer key.
	BNE TEST_2007StressTest_Fail       ; If it's not a match, fail the test.
	INX                                ; Increment X for the next read from the answer key.
TEST_2007StressTest_EvalSkip1:	
	INY                                ; Increment Y for the next loop.
	CPX #$AA                           ; If X = $AA then we read all the bytes.
	BNE TEST_2007StressTest_EvalLoop1  ; Loop until X = $AA

	;; END OF TEST ;;

	LDA #1
	RTS
;;;;;;;

TEST_2007StressTest_Fail:
	JMP TEST_Fail
	
TEST_2007StressTest_TimingLoop:
	LDA #$18 ; 28004
	STA $2006; 28008
	LDA #$00   ; 28010
	STA $2006; 28014
	; disable rendering
	LDA #0   ; 28016
	STA $2001; 28018
	JSR ClockslideFromWord ; 
	.word 1779-12
	RTS
;;;;;;;

FAIL_InternalDataBus1:
	JMP TEST_Fail

TEST_StaleSpriteShiftRegs:
	
	;;; Test 1 [Stale Sprite Shift Registers]: Verify sprite zero hits are working. ;;;

	JSR VerifySpriteZeroHits      ; We already have a subroutine to verify sprite zero hits are working properly.
	BEQ FAIL_InternalDataBus1 ; If they aren't fail the test.
	INC <ErrorCode

	;;; Test 2 [Stale Sprite Shift Registers]: Disabling rendering does not stop the sprite counters. ;;;
	; Basically, if a sprite should be drawn at a specific X coordinate, disabling rendering before that dot won't affect it.

	JSR SetUpSpriteZero           ; Prepare sprite zero with the following values:
	.byte $04, $C5, $03, $FE      ; 1x8 pixel stripe, but it's placed at X=$FE.	
	JSR OAMDMAWithPage2           ; OAM DMA with page 2.
	
	JSR WriteToPPUADDRWithByte    ; Put a box at $2C1F for the attempted sprite zero hit (that will fail)
	.byte $2C, $1D                ; Address $2C1D (Slightly to the left of the upper right corner of the screen.)
	.byte $FE, $FF                ; CHR $FE, (solid 8x8 box) followed by the terminator byte.
	
	JSR WriteToPPUADDRWithByte    ; While we're here, we might as well put a box at $2C00 for the next part of the test.
	.byte $2C, $00                ; Address $2C00 (upper left corner of the screen.)
	.byte $FE, $FF                ; CHR $FE, (solid 8x8 box) followed by the terminator byte.
	
	JSR ResetScroll_2C00          ; Reset the scroll to nametable address $2C00.
	
	JSR Sync_ToLine0Dot1          ; sync the CPU to dot 1 of scanline 0.
	JSR ClockslideFromWord        ; stall 568 CPU cycles. (stall until scanline 5 dot 0)
	.word 568                     ; ^
	LDA #0                        ;
	STA $2001                     ; Disable rendering around dot 15-ish
	LDA #$1E                      ;
	STA $2001                     ; Enable rendering around dot 33-ish
	                              ; Rendering was disabled for 18 ppu cycles, but the sprite counters were NOT halted during that time.
	                              ; If they were halted, then the sprite wouldn't be drawn at all, as HBlank would begin before the counters reach zero.
	                              ; But since they weren't halted, the sprite will still be drawn at X=FE, therefore the sprite zero hit still works.
	                              ; Oh, right. Also an important detail... the background character we're colliding with is being drawn at $2C1D, which is NOT the right edge of the screen.
	                              ; Disabling rendering briefly does cause the 'v' register to stop updating, so it falls behind a few tiles, and draws that character on the right edge of the screen for that scanline.
	JSR WaitForVBLSpriteZeroHit   ; Wait for vblank and load A with $2002.6
	BEQ FAIL_StaleSpriteShiftRegs ; Fail the test if a sprite zero hit did not occur here.
	INC <ErrorCode

	;;; Test 3 [Stale Sprite Shift Registers]: Disabling rendering does stop the sprite shifters. ;;;
	; However, the actual process of using the shift register and drawing the sprite does get paused during Forced Blanking.

	JSR SetUpSpriteZero           ; Prepare sprite zero with the following values:
	.byte $04, $C5, $03, $30      ; 1x8 pixel stripe, but it's placed at X=$30.	
	JSR OAMDMAWithPage2           ; OAM DMA with page 2.

	JSR Sync_ToLine0Dot1          ; sync the CPU to dot 1 of scanline 0.
	JSR ClockslideFromWord        ; stall 562 CPU cycles. (stall until scanline 4 dot 322)
	.word 562                     ; ^
	LDA #0                        ;
	STA $2001                     ; Disable rendering around dot 0-ish, while the background shifters are full.
	JSR ClockslideFromWord        ; stall 1130 CPU cycles. (stall until scanline 14 dot 324)
	.word 1130                    ; ^
	LDA #$1E                      ;
	STA $2001                     ; Enable rendering around scanline 14 dot 340
	JSR WaitForVBLSpriteZeroHit   ; Wait for vblank and load A with $2002.6
	BEQ FAIL_StaleSpriteShiftRegs ; Fail the test if a sprite zero hit did not occur here.
	INC <ErrorCode

	;;; Test 4 [Stale Sprite Shift Registers]: Additional check that a sprite at X=$FF doesn't trigger a sprite zero hit. ;;;
	
	JSR SetUpSpriteZero           ; Prepare sprite zero with the following values:
	.byte $03, $C5, $03, $FF      ; 1x8 pixel stripe, but it's placed at X=$FF.	
	JSR OAMDMAWithPage2           ; OAM DMA with page 2.
	
	JSR WaitForVBLSpriteZeroHit   ; Wait for vblank and load A with $2002.6
	BNE FAIL_StaleSpriteShiftRegs ; Fail the test if a sprite zero hit occurred here.
	INC <ErrorCode

	;;; Test 5 [Stale Sprite Shift Registers]: What if we prepare the sprite counter but don't let the counter activate on dot 339? ;;;

	; More info about how the sprite shifters work in case you need it:
	; The sprites are only drawn after their "shifter counter" reaches zero. (each sprite being drawn has their own shifter counter)
	; This shifter counter is initialized during sprite fetch when the X position of a sprite is determined. (using the value of the X position.)
	; The shifter counter has two modes: "halted" and "counting".
	; - When halted, the sprite is being drawn, and the sprite shifter is shifting.
	; - when counting, the counter is simply decremented until it reaches zero. Once it reaches zero, it switches to "halted" mode.
	; - If the ppu is rendering on dot 339, then the shifter counters are set to "counting". 
	;   - If rendering was not enabled on dot 339, the shifter counters will be in whatever state they were previously in, which is likely "halted".
	; The plan for this test is to let the counter reload with $FF, but leave the state as "halted" which will draw the sprite immediately as soon as rendering is enabled.
	
	; Rendering will be disabled before dot 339, and it will remaining that way through dot 339 (and quite a good bit into the following scanline).
	; In other words, Dot 339 will be during F-Blank.
	; This prevents the counters from changing their state from "halted" to "counting". 
	; Since they will be in the "halted" state as soon as rendering is enabled, the sprite will be draws as soon as rendering is enabled, triggering the sprite zero hit.

	JSR Sync_ToLine0Dot1          ; sync the CPU to dot 1 of scanline 0.
	JSR ClockslideFromWord        ; stall 447 CPU cycles.
	.word 447                     ; ^
	LDA #0                        ; A value of 0 to disable rendering.
	STA $2001                     ; this instruction begins on scanline 3, dot 325. Accounting for the delay, rendering should be disabled around dot 334 or 335.
	JSR Clockslide_50             ; stall a while so HBlank can end.
	LDA #$1E                      ; A value of $1E to enable both sprites and the background, including the 8 pixels on the left edge of the screen.
	STA $2001                     ; this instruction begins on scanline 4, dot 152. Accounting for the delay, rendering should be enabled around dot 161 or 162.
	
	JSR WaitForVBLSpriteZeroHit   ; Wait for vblank and load A with $2002.6
	BEQ FAIL_StaleSpriteShiftRegs ; Fail the test if a sprite zero hit did NOT occur this time.
	
	INC <ErrorCode


	;;; Test 6 [Stale Sprite Shift Registers]: Can a sprite at X=$FF trigger a sprite zero hit by preventing the shifter from reloading during HBlank? ;;;
	; Disabling rendering on dot 257 (or 258 depending on clock alignment) will prevent the sprite shifters from being reloaded.
	; Sprite zero's shifter was never fully shifted, and will stop shifting during HBlank.
	; So if we re-enable rendering during the ppu idle period, we can shift the rest of sprite zero's shifter on the following scanline to trigger the sprite zero hit.

	; When we run this test, the sprite counter will be set up with $FF.
	; Then every visible ppu cycle, this counter is decremented until 0 where the sprite is drawn and the sprite shifter will begin shifting.
	; This results in a single pixel drawn at X=$FF for sprite zero.
	; Since the sprite shifters do not shift while rendering is disabled (or blanked) they stop shifting during HBlank.
	; Then we disable rendering until the ppu idle period, skipping the re-initialization of the counter.
	; Since the counter is still zero, and the shift register still has contents, the sprite will be drawn immediately as soon as rendering is re-enabled.
	; Rendering will be enabled before dot 339, but since sprite zero's shifter counter is already at zero, it will just be set to halted mode again, and immediately draw the sprite on the first pixel.

	JSR Sync_ToLine0Dot1          ; sync the CPU to dot 1 of scanline 0.
	JSR ClockslideFromWord        ; stall 535 CPU cycles.
	.word 535                     ; ^
	LDA #0                        ; A value of 0 to disable rendering.
	STA $2001                     ; this instruction begins on scanline 4, dot 248. Accounting for the delay, rendering should be disabled around dot 258 or 259.
	LDA #$1E                      ; A value of $1E to enable both sprites and the background, including the 8 pixels on the left edge of the screen.
	JSR Clockslide_20             ; stall 17 CPU cycles to wait for the end of HBlank.
	STA $2001                     ; this instruction begins on scanline 4, dot 326. Accounting for the delay, rendering should be enabled around dot 336 or 337.
	JSR WaitForVBLSpriteZeroHit   ; Wait for vblank and load A with $2002.6
	BEQ FAIL_StaleSpriteShiftRegs ; Fail the test if a sprite zero hit did NOT occur this time.

	;; END OF TEST ;;	

	LDA #1
	RTS
;;;;;;;

FAIL_StaleSpriteShiftRegs:
	JMP TEST_Fail



WaitForFrameCounterIRQFlag:
	LDA #$00               ;
	STA $4017              ; Reset the APU Frame Counter
	JSR ClockslideFromWord ; Wait for a while.
	.word 30000            ;
	RTS                    ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

FAIL_DMALandingOnWrite1:             ;
	JMP FAIL_AndDisableAudioChannels ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;; DMA Landing on Write ;;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;	
TEST_DMALandingOnWrite:
	;;; Test 1 [DMA Landing on Write]: Open bus should not always read 00 ;;;
	LDA $4000                        ;
	BEQ FAIL_DMALandingOnWrite1      ;
                                     ; Don't bother updating the error code, since I need to use an STX to fix it after this anyway.

	;;; Test 2 [DMA Landing on Write]: The DMC DMA can update the data bus when reading from open bus ;;;
	JSR TEST_DMA_Plus_OpenBus        ;
	LDX #2                           ; The DMA Plus Open Bus test increments the error code, so let's fix it real quick.
	STX <ErrorCode                   ;
	CMP #1                           ;
	BNE FAIL_DMALandingOnWrite1      ;
                                     ; Don't bother updating the error code, since I need to use an STX to fix it after this anyway.
	
	;;; Test 3 [DMA Landing on Write]: The PPU memory-mapped IO registers have working mirrors ;;;
	JSR WaitForVBlank
	JSR TEST_PPURegMirroring         ;
	LDX #3                           ; The DMA Plus Open Bus test increments the error code, so let's fix it real quick.
	STX <ErrorCode                   ;
	CMP #1                           ;
	BNE FAIL_DMALandingOnWrite1      ;
	INC <ErrorCode                   ;

	;;; Test 4 [DMA Landing on Write]: The DMC DMA cannot happen on a write cycle ;;;
	; This test will verify two things:
	; 1. The DMC DMA cannot occur on a write cycle.
	; 2. If the DMC DMA is delayed due to a write cycle, then the get/put alignment is different, skipping a cycle of the DMA.
	JSR WaitForFrameCounterIRQFlag   ; Wait for the APU Frame Counter IRQ flag
	JSR DMASync_50CyclesRemaining    ;
	LDA #$4F                         ; Loop this sample
	STA $4010                        ;
	JSR Clockslide_38                ;
	LDA #$10                         ; Keep the DMC enabled.
	STA $4015                        ; [Opcode] [Operand] [Operand] {WRITE}
	; Surprise! The DMC DMA is delayed by a cycle! And check this out...
	; [Get (halt)] [Put] [Get]
	; And the DMA ends after just 3 cycles!
	; That means the next DMC DMA is in 429 cycles
	; In the meantime, let's check if the DMC DMA read from $4015
	LDA $4015                        ;
	AND #$40                         ; Filter for the frame counter IRQ flag.
	BEQ FAIL_DMALandingOnWrite1      ; Fail the test if the flag is cleared
	INC <ErrorCode                   ;
	
	;;; Test 5 [DMA Landing on Write]: The DMC DMA is shorter if starting on a Get cycle ;;;
	JSR ClockslideFromWord           ;
	.word 412                        ;
	LDA $4000                        ;
	BNE FAIL_DMALandingOnWrite1      ;
	INC <ErrorCode                   ;
	
	;;; Test 6 [DMA Landing on Write]: If the DMC DMA would land on two consecutive write cycles, it gets delayed by 2 cycles and then takes 4 whole cycles ;;;
	JSR DMASync_50CyclesRemaining    ;
	LDA #$4F                         ; Loop this sample
	STA $4010                        ;
	JSR Clockslide_39                ;
	INC $5000                        ; [Opcode] [Operand] [Operand] [Read] {WRITE} {WRITE}
	                                 ; [Put (halt)] [Get (halt)] [Put] [Get]
	JSR ClockslideFromWord           ;
	.word 425                        ;
	LDA $4000                        ;
	BNE FAIL_DMALandingOnWrite1      ;
	INC <ErrorCode                   ;
	
	;;; Test 7 [DMA Landing on Write]: Load DMAs can have a 4 cycle delay ;;;
	; NOTE: Some CPU's have been seen to take an extra APU cycle for the Load DMA to occur.
	; If you fail this error code, we'll try again with the additional APU cycle.
	LDA #$0                          ;
	STA $4015                        ;
	JSR Clockslide_1000              ;
	STA $4014                        ;
	LDA <$00                         ; [get] [put] [get]
	LDA #$10                         ; [put] [get]
	STA $4015                        ; [put] [get] [put] [GET]
	LDA $4000                        ; [put] [get] [put] [DMC DMA (get)]
	BNE FAIL_DMALandingOnWrite4Delay ;
	INC <ErrorCode                   ;

	;;; Test 8 [DMA Landing on Write]: Load DMAs can have a 3 cycle delay ;;;
	LDA #0                           ;
	STA $4015                        ; disable DMC
	; The idea:
	; write to $4015 while the PC is at $3FFF
	; Then read $A5 from $3FFF running LDA <$A5, reading the value $E8
	; Then the load DMA should run overwriting the data bus with $00 instead of letting INX run.
	; Then we check if X != 0
	
	JSR SetBRKRoutineFromWord        ;
	.word TEST_DMALandingOnWrite_BRK ;
	
	JSR WaitForVBlank                ;
	
	LDA #$A5                         ;
	JSR SetPPUReadBufferToA          ;
	JSR ResetScroll                  ;
	
	LDA <$81                         ; Make a copy of these values on the zero page, since we need to use these addresses for the open bus tomfoolery.
	STA <$00                         ;
	LDA <$82                         ;
	STA <$01                         ;
	LDA <$A5                         ;
	STA <$02                         ;
	
	LDA #$15                         ;
	STA <$81                         ;
	LDA #$40                         ;
	STA <$82                         ;
	LDA #$E8                         ;
	STA <$A5                         ;
	
	STA $4014                        ; Use an OAM DMA to sync to a get cycle.
	; Get cycle.
	
	LDA #$81                         ;
	STA $2002                        ; Set the PPU io bus to #$81
	
	LDY #0                           ;
	LDX #0                           ;
	LDA #$10                         ;
	JMP $3FFD                        ;
	; STA ($81), Y (Write $10 to $4015)
	; LDA <$A5 (Data bus = $E8)
	
FAIL_DMALandingOnWrite4Delay:        ; If you failed this specific test, then it's possible you are running this on a console revision that takes an extra APU cycle before the load DMA occurs.
	JMP TEST_DMALandingOnWrite6Delay ; Let's run the rest of the error codes under that assumption.

TEST_DMALandingOnWrite_BRK:

	PLA
	PLA
	PLA

	LDA <$00                         ; Fix the zero page RAM we modified.
	STA <$81                         ;
	LDA <$01                         ;
	STA <$82                         ;
	LDA <$02                         ;
	STA <$A5                         ;

	CPX #$00                         ;
	BNE FAIL_DMALandingOnWrite       ;
	INC <ErrorCode                   ;
	
	;;; Test 9 [DMA Landing on Write]: Load DMAs also cannot land on write cycles ;;;
	LDA #0                           ;
	STA $4015                        ; disable DMC
	JSR WaitForFrameCounterIRQFlag   ;
	LDA #$10                         ;
	STA $4014                        ; Trigger an OAM DMA to align with a Get cycle next.
	LDA $00                          ; delay 3 cycles to sync with put cycle.
	STA $4015                        ; [Opcode (put)] [Operand (get)] [Operand (put)] [Write (get)]
	STA $4015                        ; [Opcode (put)] [Operand (get)] [Operand (put)] {Write (get)} This delays the DMA by a cycle, and does NOT read from $4015
	LDA $4015                        ;
	AND #$40                         ; Filter for the Frame Counter IRQ Flag
	BEQ FAIL_DMALandingOnWrite       ;
	INC <ErrorCode                   ;

	;;; Test A [DMA Landing on Write]: Load DMAs that get delayed by 1 cycle take 4 cycles ;;;
	JSR DMASync_50CyclesRemaining    ;
	JSR Clockslide_50                ;
	; 4 cycle DMA
	; [Put cycle]
	; Next DMA in 428 cycles.
	LDA #$0                          ; +2 cycles
	STA $4015                        ; +4 cycles
	JSR ClockslideFromWord           ; Stall
	.word 422
	JSR ClockslideFromWord           ; Stall
	.word 432
	; A DMA does not happen here, but the timer is reset here. 432 cycles to go.
	LDA #$4F                         ; +2 cycles
	STA $4010                        ; +4 cycles
	LDA #$10                         ; +2 cycles
	STA $4015                        ; +4 cycles
	STA $5000                        ; +4 cycles
	                                 ; +4 cycle long DMA
	                                 ; Next DMA in 413 cycles
	JSR ClockslideFromWord           ; Stall for 409 cycles
	.word 409                        ; ^
	LDA $4000                        ; read from open bus immediately after the DMA.
	BNE FAIL_DMALandingOnWrite       ;	
	
	;; End Of Test ;;                ;
	LDA #5                           ;
	RTS                              ;	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
FAIL_DMALandingOnWrite:              ;
	JMP FAIL_AndDisableAudioChannels ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_DMALandingOnWrite6Delay:
	;;; Test 7 [DMA Landing on Write]: Load DMAs can have a 6 cycle delay. (alternate behavior) ;;;
	; NOTE: Some CPU's have been seen to take an extra APU cycle for the Load DMA to occur. We're testing for one of these consoles now.
	LDA #$0                          ;
	STA $4015                        ;
	JSR Clockslide_1000              ;
	STA $4014                        ;
	LDA <$00                         ; [get] [put] [get]
	LDA #$10                         ; [put] [get]
	STA $4015                        ; [put] [get] [put] [GET]
	NOP                              ; [put] [get]
	LDA $4000                        ; [put] [get] [put] [DMC DMA (get)]
	BNE FAIL_DMALandingOnWrite       ; If you fail this one, then you simply fail.
	INC <ErrorCode                   ;

	JSR Print_3APUCycleText

	;;; Test 8 [DMA Landing on Write]: Load DMAs can have a 5 cycle delay (alternate behavior) ;;;
	LDA #0                           ;
	STA $4015                        ; disable DMC
	JSR Clockslide_1000              ;
	
	LDX #1
	STA $4014                        ;
	LDA #$10                         ; [get] [put]
	STA $4015                        ; [get] [put] [get] [PUT]
	LDA $3FFF,X                      ; [get] [put] [get] [put] [DMC DMA (get)]
FAIL_DMALandingOnWrite_BNE:          ; (I make a BNE FAIL land here so I can re-use this BNE to the actual fail that was out of range from the first BNE.)
	BNE FAIL_DMALandingOnWrite       ; 
	INC <ErrorCode                   ;
	
	;;; Test 9 [DMA Landing on Write]: Load DMAs also cannot land on write cycles ;;;
	LDA #0                           ;
	STA $4015                        ; disable DMC
	JSR WaitForFrameCounterIRQFlag   ;
	LDA #$10                         ;
	STA $4014                        ; Trigger an OAM DMA to align with a Get cycle next.
	LDA $00                          ; delay 3 cycles to sync with put cycle.
	STA $4015                        ; [Opcode (put)] [Operand (get)] [Operand (put)] [Write (get)]
	NOP                              ; [Opcode (put)] [Dummy (get)]
	STA $4015                        ; [Opcode (put)] [Operand (get)] [Operand (put)] {Write (get)} This delays the DMA by a cycle, and does NOT read from $4015
	LDA $4015                        ;
	AND #$40                         ; Filter for the Frame Counter IRQ Flag
	BEQ FAIL_DMALandingOnWrite       ;
	INC <ErrorCode                   ;

	;;; Test A [DMA Landing on Write]: Load DMAs that get delayed by 1 cycle take 4 cycles ;;;
	JSR DMASync_50CyclesRemaining    ;
	JSR Clockslide_50                ;
	; 4 cycle DMA
	; [Put cycle]
	; Next DMA in 428 cycles.
	LDA #$0                          ; +2 cycles
	STA $4015                        ; +4 cycles
	JSR ClockslideFromWord           ; Stall
	.word 422
	JSR ClockslideFromWord           ; Stall
	.word 432
	; A DMA does not happen here, but the timer is reset here. 432 cycles to go.
	LDA #$4F                         ; +2 cycles
	STA $4010                        ; +4 cycles
	LDA #$10                         ; +2 cycles
	STA $4015                        ; +4 cycles
	NOP                              ; +2 cycles
	STA $5000                        ; +4 cycles
	                                 ; +4 cycle long DMA
	                                 ; Next DMA in 411 cycles
	JSR ClockslideFromWord           ; Stall for 407 cycles
	.word 407                        ; ^
	LDA $4000                        ; read from open bus immediately after the DMA.
	BNE FAIL_DMALandingOnWrite_BNE   ;	
	
	;; End Of Test ;;                ;
	LDA #9                           ;
	RTS                              ;	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

FAIL_DMCPlaybackRate:               ;
	JMP TEST_Fail                   ;
	                                ;
TEST_DMCPlaybackRate:               ;
	;;; Test 1 [DMC Playback Rate]: Do you pass DMA + Open Bus? ;;;
	JSR TEST_DMA_Plus_OpenBus       ;
	LDX #1                          ; The DMA Plus Open Bus test increments the error code, so let's fix it real quick.
	STX <ErrorCode                  ;
	CMP #1                          ;
	BNE FAIL_DMCPlaybackRate        ;
	INC <ErrorCode                  ;
	LDX #0                          ; Reset X for the upcoming loop.
	                                ;
	LDA #$20                        ; This upcoming loop needs to stall for very precise amounts of CPU cycles.
	STA <$60                        ; Unfortunately, this precise amount needs to be different in each iteration of this loop.
	LDA #LOW(ClockslideFromWord)    ; My solution involves a `JSR ClockslideFromWord` in RAM, and I can just change the arguments in the loop.
	STA <$61                        ;
	LDA #HIGH(ClockslideFromWord)   ;
	STA <$62                        ;
	LDA #$60                        ;
	STA <$65                        ;
	                                ;
	;;; Test 2 through H [DMC Playback Rate]: Does the DMC take the correct number of APU cycles between DMA's with every sample rate? ;;;
	                                ; We're just going to store (the X register | $40) to $4010, so we start with sample rate $00 and work up to rate $0F.
TEST_DMCPlaybackRate_Loop:          ;
	LDA DMCPR_DelayLO, X            ;
	STA <$63                        ; The low byte of the clockslide
	LDA DMCPR_DelayHI, X            ;
	STA <$64                        ; the high byte of the clockslide
	                                ;
	JSR DMASync_50CyclesRemaining   ;
	TXA                             ;
	ORA #$40                        ;
	STA $4010                       ; By this point, the DMC timer/lfsr has been refreshed already, so the write to $4010 won't affect the upcoming DMA.
	JSR Clockslide_42               ;
	; DMA happens here.
	JSR $0060                       ; This leads to a ClockslideFromWord, which will stall for precisely the amount determined by DMCPR_DelayHI and DMCPR_DelayLO.
	LDA $4000                       ; The DMA should land just before the read from open bus.
	BNE FAIL_DMCPlaybackRate        ;
	                                ;
	INC <ErrorCode                  ;
	                                ;
	INX                             ;
	CPX #$10                        ;
	BNE TEST_DMCPlaybackRate_Loop   ;
	                                ;
	LDA #1                          ;
	RTS                             ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DMCPR_Overhead = 19                 ; How many cycles are consumed by jumping to RAM and back?
DMCPR_DelayHI:                      ;
	.byte HIGH(3424-DMCPR_Overhead) ;
	.byte HIGH(3040-DMCPR_Overhead) ;
	.byte HIGH(2720-DMCPR_Overhead) ;
	.byte HIGH(2560-DMCPR_Overhead) ;
	.byte HIGH(2288-DMCPR_Overhead) ;
	.byte HIGH(2032-DMCPR_Overhead) ;
	.byte HIGH(1808-DMCPR_Overhead) ;
	.byte HIGH(1712-DMCPR_Overhead) ;
	.byte HIGH(1520-DMCPR_Overhead) ;
	.byte HIGH(1280-DMCPR_Overhead) ;
	.byte HIGH(1136-DMCPR_Overhead) ;
	.byte HIGH(1024-DMCPR_Overhead) ;
	.byte HIGH(848-DMCPR_Overhead)  ;
	.byte HIGH(672-DMCPR_Overhead)  ;
	.byte HIGH(576-DMCPR_Overhead)  ;
	.byte HIGH(432-DMCPR_Overhead)  ;
	                                ;
DMCPR_DelayLO:                      ;
	.byte LOW(3424-DMCPR_Overhead)  ;
	.byte LOW(3040-DMCPR_Overhead)  ;
	.byte LOW(2720-DMCPR_Overhead)  ;
	.byte LOW(2560-DMCPR_Overhead)  ;
	.byte LOW(2288-DMCPR_Overhead)  ;
	.byte LOW(2032-DMCPR_Overhead)  ;
	.byte LOW(1808-DMCPR_Overhead)  ;
	.byte LOW(1712-DMCPR_Overhead)  ;
	.byte LOW(1520-DMCPR_Overhead)  ;
	.byte LOW(1280-DMCPR_Overhead)  ;
	.byte LOW(1136-DMCPR_Overhead)  ;
	.byte LOW(1024-DMCPR_Overhead)  ;
	.byte LOW(848-DMCPR_Overhead)   ;
	.byte LOW(672-DMCPR_Overhead)   ;
	.byte LOW(576-DMCPR_Overhead)   ;
	.byte LOW(432-DMCPR_Overhead)   ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



CopyOAMToPage5:            ;
	LDX #0                 ;
CopyOAMToPage5Loop:        ;
	LDA $2004              ; read the value from OAM
	STA $2004              ; increment OAM Address.
	STA $500,X             ; store the value in RAM
	INX                    ; Increment X until it overflows
	BNE CopyOAMToPage5Loop ;
	RTS                    ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;


ClearNametable2_WithF0:
	LDA #$F0
	.byte $2C ; BIT Absolute. (skip the LDA #24)
ClearNametable2_With24:
	LDA #$24
	.byte $2C ; BIT Absolute. (skip the LDA #0)
ClearNametable2:
	LDA #0
ClearNametable2_s:
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDY #$C0
	LDX #4
TEST_RMW2007_ClearNametable2Loop:
	STA $2007
	DEY
	BNE TEST_RMW2007_ClearNametable2Loop
	DEX
	BNE TEST_RMW2007_ClearNametable2Loop
	LDA #$FF
	LDY #$40
	TEST_RMW2007_ClearNT2Loop2:
	STA $2007
	DEY
	BNE TEST_RMW2007_ClearNT2Loop2	
	RTS
;;;;;;;

TEST_AttributesAsTiles:
	;;; Test 1 [Attributes as Tiles]: The attribute table bytes can be rendered as tile data if the VRAM Address is set to $23C0, or 2FC0 ;;;
	; In this example, I'm moving the VRAM Address (the v register of the PPU) to $2FC0.
	; This results in the top 16 scanlines on the screen reading from $2FC0 through $2FFF as tile data!
	; In this test, I write the value $24 to all of these bytes, (an empty tile) except for a single tile, where I write $25 (a '.' symbol.)
	; This test relies on a sprite zero hit with the attribute tiles being rendered.

	JSR DisableRendering
	JSR ClearNametable2_With24 ; Nametable 2 is polluted from other tests. Since it gets drawn during this test, let's clear it first.

	JSR SetPPUADDRFromWord ; move the v register to $2FC0
	.byte $2F, $C0

	LDA #$24
	LDX #$40
TEST_AttributesAsTiles_loop:
	STA $2007	; Write $24 to the following $40 bytes. (everything from $2FC0 to $2FFF)
	DEX
	BNE TEST_AttributesAsTiles_loop

	JSR SetPPUADDRFromWord ; move the v register to $2FC8
	.byte $2F, $C8
	LDA #$25
	STA $2007 ; Write $25 to VRAM $2FC8.
	JSR SetUpSpriteZero
	.byte $00, $25, $FF, $40

	JSR SetPPUADDRFromWord ; Set the v and t registers to $2FC0 for the test.
	.byte $2F, $C0	
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BEQ FAIL_AttributesAsTiles ; If sprite zero hit did not occur, fail the test.
	; Let's also verify the sprite zero hits are properly working by intentionally missing this sprite zero hit.
	JSR SetUpSpriteZero
	.byte $00, $25, $FF, $42
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BNE FAIL_AttributesAsTiles ; If sprite zero hit *did* not occur, fail the test.
	INC <ErrorCode
	
	;;; Test 2 [Attributes as Tiles]: With a vertical nametable arrangement, which nametable is drawn when 't' points to the attribute tables? ;;;
	; Surprise! It should render the same nametable as the attribute bytes we are looking at!
	LDA #0
	STA <dontSetPointer
	JSR PrintCHR
	.word $2C38
	.byte $25, $FF
	JSR SetPPUADDRFromWord ; Set the v and t registers to $2FC0 for the test.
	.byte $2F, $C0	
	JSR SetUpSpriteZero
	.byte $18, $25, $FF, $C0
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BEQ FAIL_AttributesAsTiles ; If sprite zero hit did not occur, fail the test.	
	INC <ErrorCode
	;;; Test 3 [Attributes as Tiles]: Just double checking here... the attributes should NOT be drawn under normal screen scroll circumstances. ;;;

	JSR SetPPUADDRFromWord ; Set the v and t registers to $2FC0 for the test.
	.byte $27, $80
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BEQ FAIL_AttributesAsTiles ; If sprite zero hit did not occur, fail the test.
	
	;; END OF TEST ;;

	LDA #1
	RTS
;;;;;;;

FAIL_AttributesAsTiles:
	JMP TEST_Fail


	.bank 1
	.org $A000	; This next line of code is located at address $A000 in the ROM.
	
DebugTest:  ; This test is no longer in use. It was a placeholder back when I had a list of tests I wanted to add, but had yet to write code for them.
	LDA #02 ; FAIL! (Error code 0 will let me know the test isn't implemented yet, hence it ran DebugTest.)
	RTS
;;;;;;;
	
TEST_RamMirroring:
	; The $500 page is cleared to all zeroes before the test.
	
	;;; Test 1 [RAM Mirroring]: Reading from mirrors. ;;;
	; When the address bus is in the range $0000 to $1FFF, the CPU will read from RAM.
	; However, RAM only has $800 bytes of memory.
	; When reading from $800 through $1FFF, the CPU still reads from RAM, but only using the lower eleven bits for the address.
	; Therefore, reading from address $0800 is the same thing as reading from $0000. Likewise, $1000 and $1800 also read address $0000.
	; These are referred to as "mirrors" of address $0000. Likewise, $1FFF is a mirror of $07FF, and so on.
	LDA #1
	STA $501 ; Store 1 at $501
	LDA #2
	STA $580 ; Store 2 at $580
	LDA $D01 ; Read from a mirror of $501
	CMP #1
	BNE TEST_Fail ; if any value other than 1 is read, that's a fail.
	LDA $1D80 ; Read from a mirror of $580
	CMP #2
	BNE TEST_Fail ; if any value other than 2 is read, that's a fail.
	INC <ErrorCode 
	
	;;; Test 2 [RAM Mirroring]: writing to mirrors. ;;;
	; The description of test 1 only mentions reading from mirrors, but writing to them follows the exact same behavior.
	LDA #3
	STA $1D02 ; write to a mirror of $502
	LDA #4
	STA $DDD ; write to a mirror of $5DD
	LDA $502 ; Read $502
	CMP #3
	BNE TEST_Fail ; if any value other than 3 is read, that's a fail.
	LDA $5DD ; Read $5DD 
	CMP #4
	BNE TEST_Fail ; if any value other than 3 is read, that's a fail.
	;; END OF TEST ;;	
	LDA #01 ; PASS!
	RTS
;;;;;;;

TEST_Fail:
	LDA <ErrorCode
	ASL A
	ASL A
	ORA #02 ; Fail
	RTS
;;;;;;;

TEST_OpenBus:
	;;; Test 1 [Open Bus]: Reading from open bus is not all zeroes. ;;;
	; Alright. What is "Open Bus"?
	; When reading from an address that isn't mapped to memory, the data pins are left "floating".
	; Let's learn about the data bus.
	; For instance, imagine LDA <$00. This is a 3 cycle instruction.
	; 1. Fetch the opcode:
	;	- The value of the PC is transferred to the Address Bus, and that address is read. The PC is also incremented.
	;	- When reading from memory, the value that gets read is placed on the data bus, which carries the 8-bit value to the CPU.
	;	- So in this example of LDA <$00, the value read is $A5, so the data bus holds $A5.
	; 2. Fetch the operand:
	;	- The value of the PC is transferred to the Address Bus, and that address is read. The PC is also incremented.
	;	- In this case, the value read is $00, which sets up the address bus for the third cycle of the LDA zeroPage instruction.
	; 3. Read from target address:
	;	- Read the value determined by the address bus. (in this case, that's address $0000)
	;	- The value at address $0000 is put on the data bus, and the CPU takes this value and overwrites the value of the A Register.
	;	
	; Great! So that's how the data bus works. But what happens if you read from somewhere not mapped to anything?
	; Let's see how LDA $5000 works. This has 4 cycles.
	; 1. Fetch the opcode: (The data bus now holds $AD)
	; 2. Fetch the first operand: (The data bus now holds $00)
	; 3. Fetch the second operand: (The data bus now holds $50)
	; 4. Read from target address:
	;	- Since there's nothing mapped to address $5000, the data bus is left floating, and nothing changes.
	;	- Since the value of the data bus is unchanged, it still holds the value $50, which was set during the third cycle.
	;
	; And that's how open bus works!
	; Open bus is typically from $4000 to $7FFF. (Except for addresses $4015 (APU_STATUS), $4016 (Controller port 1), and $4017 (Controller port 2)
	; If the cartridge has "PRG RAM", which is typically from $6000 to $7FFF, then those addresses wouldn't be open bus since they are mapped to something.
	; This cartridge doesn't have any PRG RAM, but I'm only going to test from the $4000 to $5FFF range.
	; Most emulators assume that (unless specified) the cartridge has PRG RAM from $6000 to $7FFF.
	; I personally think that PRG RAM should not exist by default, but the iNES format would disagree.
	; Therefore this ROM needs to be NES 2.0 just to guarantee the open bus there, assuming the emulator is NES 2.0 compliant.
	; But for simplicity, this ROM isn't using a NES 2.0 header, so I'll just avoid checking that range entirely.
	;
	; anyway, some emulators might just assume reading from this range always returns 00, which is incorrect. Let's test for that!
	LDA $5000
	BEQ TEST_Fail
	LDA $4654
	BEQ TEST_Fail
	INC <ErrorCode 
	
	;;; Test 2 [Open Bus]: Reading from open bus always returns the high byte of the address read. ;;;
	; As explained above, when reading from one of these addresses, the second operand is the value that remains on the data bus.
	; so, reading from $5501 should set A to $55, as the high byte is the most recently read value.	
	LDA $5501
	CMP #$55
	BNE TEST_Fail
	LDA $4018
	CMP #$40
	BNE TEST_Fail
	LDA $5FFF
	CMP #$5F
	BNE TEST_Fail
	INC <ErrorCode
	
	;;; Test 3 [Open Bus]: Indexed addressing crossing a page boundary does not update the data bus. ;;;
	; But the rule of "the high byte is the value returned" isn't always the case.
	; As you can see, using an offset to cross a page boundary will not update the data bus!
	LDY #$10
	LDA $50F8, Y ; This offset changes the high byte of the value read, but not the data bus. (Read from $5108, the value read should be $50)
	CMP #$50
	BNE TEST_Fail
	INC <ErrorCode
	
	;;; Test 4 [Open Bus]: The data bus actually exists, and the open bus behavior isn't being faked. ;;;
	; This is tested by moving the program counter to open bus, and running a very choreographed function.
	; Here is what is expected to run in open bus:
	; LSR <$56, X
	; RTS
	;
	; Here's what could go wrong:
	; Open bus behavior could be faked, specifically by always returning the high byte from this address range.
	; in which case, `LSR <$56, X` will run until $5700, running `SRE <$57, X` until $5800, running `CLI` until $5900, and so on.
	; In that case, once the PC reaches $6000, it will run RTS, however the flags and stuff will be wrong, so we can check for that.
	;	-In theory we already ruled this behavior out with previous tests... but who knows. A lot could go wrong with emulation.
	;
	; It's also possible the same thing will happen, but instead of RTS, it runs BRK. Either way, that's a fail.
	; Since that's a possibility, set up the IRQ routine.
	;
	; It's also possible the JSR instruction does things out of order, leaving the wrong value on the data bus. I can't really predict what will happen then, but just so we're clear:
	; Here are all the cycles of JSR. (Simplified. JSR is actually a super odd instruction. I recommend looking at it in visual 6502 some time.)
	; 1: Read the opcode.
	; 2: Read the first operand.
	; 3: Dummy read from stack.
	; 4: Push PC High to the stack.
	; 5: Push PC Low to the stack.
	; 6: Read the second operand.
	;
	; See [JSR Edge Cases] test 3.

	LDX #0
TEST_OpenBus_PrepIRQLoop:
	LDA TEST_OpenBus_IRQRoutine,X ; TEST_OpenBus_IRQRoutine can be found at the end of this test. It's just a bunch of PLA's and a JMP to TEST_Fail.
	STA $600, X
	INX
	CPX #8
	BNE TEST_OpenBus_PrepIRQLoop
	; and prep for the test:
	LDA #$C0 ; this will get ROR'ed into an RTS instruction... hopefully.
	STA <$56 ; store it in RAM, ready for the test.
	LDX #0	 ; X needs to be zero for this.
	JSR $5600; open bus!
	; We made it back safely
	; if a BRK occurred (possibly at $6000), or if we executed into $8000, we failed.
	LDA <$56
	CMP #$60
	BNE TEST_Fail
	INC <ErrorCode 
	
	;;; Test 5 [Open Bus]: Dummy Reads update the data bus, test by reading $4000 ;;;
	; This doubles as a test of dummy read cycles, and the PPU IO bus. Here's what happens.
	; LDA $3FFF, X (X=$01)
	; 1: fetch opcode 
	; 2: fetch low byte
	; 3: fetch high byte, add the X offset to the low byte
	; 4: READ $3F00, then fix the high byte
	; 5: READ $4000.
	;
	; $3F00 is a mirror of $2000, which returns the PPU IO Bus when read.
	; So we need to set the PPU Bus to something first.
	LDA #0
	STA $2002
	LDX #$01
	; let's run the test.
	LDA $3FFF,X 
	BNE TEST_Fail
	; Let's set the PPU Bus to $FF and run it again!
	LDA #$FF
	STA $2002

	NOP
	NOP ; I need address $A0A0 to be something very specific (in order to prevent an incorrect emulation from crashing), so I'm adding some NOPs here.
	BNE TEST_OpenBus_ContinueTest5 ; Skip to TEST_OpenBus_ContinueTest4
	;; If you are reading this for test 5, just ignore these next few lines. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TEST_OpenBusA0A0:              ; This is a fail-safe for test 8. It needed to be at address $A0A0.	         ;;
	SEI						   ; The RTI instruction pulled off some junk and we need to re-set the i flag.  ;;
	LDX #1                     ; X=1, which is used to tell test 8 that it failed.                           ;;
	JMP TEST_OpenBus_PostTest8 ; Jump to the end of test 8.                                                  ;;
TEST_OpenBus_ContinueTest5:    ; Anyway, that was the greatest crime against programming I've ever committed.;;
	;; And now, back to your regularly scheduled program. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	
	LDA $3FFF,X
	CMP #$FF ; Check if the dummy read set the data bus to $FF.
TEST_Fail_1p5:
	BNE TEST_Fail
	INC <ErrorCode 
	
	;;; Test 6 [Open Bus]: The upper 3 bits when reading from the controller are open bus. ;;;
	; This is just checking to see if the controllers have the open bus bits.
	LDA $4016
	AND #$E0
	CMP #$40 ; When running LDA $4016, bit 6 is likely to be set.
	BNE TEST_Fail_1p5
	LDA $4017
	AND #$E0
	CMP #$40 ; When running LDA $4017, bit 6 is likely to be set.
	BNE TEST_Fail_1p5
	; This doubles as a test of dummy read cycles, and the PPU IO bus.
	LDA #$F0
	STA $2002	; Set the PPU IO bus to $F0
	LDX #$17
	LDA $3FFF, X ; dummy read $2006. (The data bus is now $F0) The offset moves the address bus to $4016, reading from controller 1 when the data bus was $F0.
	AND #$E0
	CMP #$E0 ; However, in this case, the open bus bits are all set.
	BNE TEST_Fail_1p5
	INX		 ; We're going to run a similar trick with controller 2, but instead of dummy reading a mirror of $2006, it will dummy read a mirror of $2007. Let's set up the ppu read buffer.
	JSR WaitForVBlank
	LDA #0
	STA <dontSetPointer
	JSR PrintCHR	; The PrintCHR function will read the 2 byte word, and following bytes up until it reads $FF (a terminator) and then fix the return address such that RTS returns to the byte after the terminator.
	.word $2C00
	.byte $F0, $FF
	; PrintCHR will return here. The .word $2C00 and ,byte $F0, $FF don't get executed.

	JSR SetPPUADDRFromWord
	.byte $2C, $00
	; SetPPUADDRFromWord will return here.
	LDA $2007 ; empty PPU buffer
	LDA $3FFF, X ; dummy read $2007 (The data bus is now $F0) The offset moves the address bus to $4017, reading from controller 2 when the data bus was $F0.
	PHA
	JSR ResetScroll	; And reset the scroll, since we just moved "v" to $2400.
	PLA
	AND #$E0
	CMP #$E0 ; However, in this case, the open bus bits are all set.
	BNE TEST_Fail2
	INC <ErrorCode
	
	;;; Test 7 [Open Bus]: Reading from $4015 does not update the data bus. ;;;
	; Address $4015 is special. All the values read here are internal to the 2A03 chip, so the data bus isn't used. 
	;
	; LDA $40FF, X (X=$16)
	; 1: fetch opcode 
	; 2: fetch low byte
	; 3: fetch high byte, add the X offset to the low byte
	; 4: READ $4015, then fix the high byte
	; 5: READ $4115.
	;
	; The value read from $4015 will be zero, but that does NOT change the data bus!
	; Therefore, the value read from $4115 will still be $40 from when the high byte was fetched.
	LDX #$16
	LDA $40FF,X
	CMP #$40
	BNE TEST_Fail2
	INC <ErrorCode 
	
	;;; Test 8 [Open Bus]: Writing always updates the data bus, even writing to $4015 ;;;
	; LSR <56,X
	; 	$CD >> 1 = $66 + Carry set
	; ROR <$66
	;	$22 >> 1 = $91
	; STA ($91),Y
	; A=60 -> ($15, $40)
	;
	; How could this one go wrong? Well, if writing to $4015 does not update the data bus, this will run RTI instead of RTS.
	; We can prep for this by pushing $A0 to the stack, so if an RTI occurs, we'll return to TEST_OpenBusA0A0
	LDX #0
	LDY #0
	LDA #$CD
	STA <$56 ; $56 = #$CD
	LDA #$22
	STA <$66 ; $66 = #$22
	LDA <$91 ; Push these to the stack
	PHA
	LDA <$92 ; These are important bytes for the test selection menu, so we'll restore these after the test.
	PHA
	LDA #$15
	STA <$91
	LDA #$40
	STA <$92 ; ($91) = $4015
	LDA #$A0
	PHA
	LDA #$60 ; A = the value of RTS
	JSR $5600 ; Jump to open bus to run this!
	; and if we made it back here, the test worked!
	; restore the values from $91 and $92
	PLA ; pull off the $A0 for the RTI guardrails.
TEST_OpenBus_PostTest8:
	PLA
	STA <$92
	PLA
	STA <$91
	TXA ; X = 0 if we ran RTS, X = 1 if we ran RTI.
	CPX #$01
	BEQ TEST_Fail2	
	INC <ErrorCode
	
	;;; Test 9 [Open Bus]: Bit 5 of address $4015 is open bus ;;;
	LDA #$20
	STA $2002
	LDX #$25
	LDA $3FF0, X
	AND #$20
	BEQ TEST_Fail2
	
	;; END OF TEST ;;	
	LDA #1
	RTS
;;;;;;;

TEST_OpenBus_IRQRoutine: 
	; This is used in test 4 when we jump to open bus. If the behavior is inaccurate, a BRK is likely to run.
	; We want to run the following code if a BRK occurs, so this gets copied to the IRQ routine in RAM.
	PLA
	PLA
	PLA
	PLA
	PLA
TEST_Fail2:
	JMP TEST_Fail ; This is part of TEST_OpenBus_IRQRoutine, but I'm re-using this JMP to save bytes.
;;;;;;;
	
TEST_ROMnotWritable:
	;;; Test 1 [ROM is not Writable]: Writing to ROM does nothing. ;;;
	; This is an NROM cartridge, so there aren't banks to swap or anything
	LDA #$06 ; 06 = FAIL
	STA CannotWriteToROM_01 ; This address holds a $01
	LDA CannotWriteToROM_01 ; If ROM was updated, you read a 2, which fails the test.
	;; END OF TEST ;;
	RTS						; else, return 1, thus passing.
;;;;;;;

TEST_PPURegMirroring:
	;;; Test 1 [PPU Register Mirroring]: PPU Registers are mirrored through $3FFF ;;;
	; The registers from $2000 to $2007 get repeated every 8 bytes.
	; I'm only testing mirrors of PPUADDR and PPUDATA, but surely if those are implemented, the rest are too.
	LDX #$28     ; Move the PPU v register to $2800
	STX $2006+8  ; A mirror of PPUADDR
	LDY #$00
	STY $2006+16 
	LDA #$01
	STA $2007+32 ; A mirror of PPUDATA
	STX $2006+64 ; Move the PPU v register back to $2800
	STY $2006+128
	LDA $2007+256; Read the buffer
	LDA $3FFF    ; Read the value at VRAM $2800
	PHA	         ; Push the results to the stack
	STX $2006    ; The test has already concluded, so let's not bother with mirrors.
	STY $2006    ; Clear that value back to a $24
	LDA #$24
	STA $2007
	JSR ResetScroll
	PLA          ; Pull the results off the stack
	CMP #$01
	BNE TEST_Fail2
	;; END OF TEST ;;
	RTS
;;;;;;;;;;;;;;;;;;

TEST_DummyReads:
	; Pre-Test preparations.
	LDA #$20
	STA <$51
	LDA #$02
	STA <$50 ; ($50) points to $2002
	LDA #$3F
	STA <$53
	LDA #$F0
	STA <$52 ; ($52) points to $3FF0
	
	;;; Test 1 [Dummy Read Cycles]: A mirror of PPU_STATUS ($2002) will be read twice by LDA $20F2, X (where X = $10). ;;;
	; Since reading $2002 clears bit 7 of PPUSTATUS, we can check if dummy reads are happening by running dummy reads on $2002, then checking bit 7.
	; Let's walk through the LDA $20F2, X instruction cycle by cycle, where X = $10
	; 1: fetch opcode 
	; 2: fetch low byte
	; 3: fetch high byte, add the X offset to the low byte
	; 4: Read $2002, if adding the offset crosses a page boundary (in this case it did), update the high byte.
	; 5: Read $2102.
	;
	; Focus on cycle 4. That's the dummy read.
	
	LDX #$10
	JSR Clockslide_29780 ; Wait a frame so the VBlank flag (bit 7) gets set
	LDA $20F2, X ; If bit 7 of A gets set, then $2002 was only read once.
	BMI TEST_Fail2
	INC <ErrorCode 
	
	;;; Test 2 [Dummy Read Cycles]: The dummy read does NOT occur if a page boundary is not crossed ;;;	
	LDX #0
	JSR Clockslide_29780 ; Wait a frame so the VBlank flag (bit 7) gets set
	LDA $2002, X ; The page boundary is not crossed, so there should only have been 1 read.
TEST_DummyReads_BPLFail: ; I ran out of bytes so the branches here are a bit cursed.
	BPL TEST_Fail2
	INC <ErrorCode 
	
	;;; Test 3 [Dummy Read Cycles]: The dummy read is on the correct address ;;;	
	; The dummy read happens after the low byte is updated, but before the high byte.
	LDX #$62
	JSR Clockslide_29780 ; Wait a frame so the VBlank flag gets set
	LDA $3FF0, X ; Dummy read $3F52 (A mirror of $2002), then read $4052 (Open bus emulation is NOT needed to pass this test!)
	LDA $2002	 ; If bit 7 of A gets set, then the dummy read was from the wrong address (bit 7 of $2002 was not cleared by the dummy read).
TEST_DummyReads_BMIFail: ; I ran out of bytes so the branches here are a bit cursed.
	BMI TEST_Fail2
	INC <ErrorCode 	
	
	;;; Test 4 [Dummy Read Cycles]: STA $2002, X (where X=0) reads $2002 once. ;;;
	LDX #0
	JSR Clockslide_29780 ; Wait a frame so the VBlank flag gets set
	STA $2002, X ; The dummy read cycle will read from $2002.
	LDA $2002	 ; If bit 7 of A gets set, then $2002 was not read during the STA
	BMI TEST_Fail2
	INC <ErrorCode 	
	
	;;; Test 5 [Dummy Read Cycles]: STA dummy read is on the correct address ;;;
	LDX #$62
	JSR Clockslide_29750 ; Wait (slightly less than) a frame so the VBlank flag gets set
	STA $3FF0, X ; The dummy read cycle will read from $2002.
	LDA $2002	 ; If bit 7 of A gets set, then $2002 was not read during the STA
	BMI TEST_DummyReads_BMIFail
	INC <ErrorCode 	

	;;; Test 6 [Dummy Read Cycles]: LDA ($2002),Y (where Y=3) does not have a dummy read. ;;;
	; The page boundary isn't crossed, so no dummy read.
	LDY #1

	JSR Clockslide_29750 ; Wait (slightly less than) a frame so the VBlank flag gets set
	LDA [$0050],Y  ; The dummy read does NOT happen because a page boundary was not crossed.
	LDA $2002 ; The dummy read didn't occur, so bit 7 should be set.
TEST_DummyReads_BPLFail2:
	BPL TEST_DummyReads_BPLFail 
	INC <ErrorCode 	
	
	;;; Test 7 [Dummy Read Cycles]: LDA ($3FF0),Y (where Y=62) dummy read occurs, and is on the correct address ;;;
	LDY #$62
	JSR Clockslide_29750 ; Wait (slightly less than) a frame so the VBlank flag gets set
	LDA [$0052],Y
	LDA $2002	 ; If bit 7 of A gets set, then $2002 was not read during the LDA
	BMI TEST_DummyReads_BMIFail
	INC <ErrorCode 
	
	;;; Test 8 [Dummy Read Cycles]: STA ($2002),Y (where Y=1) does not have a dummy read. ;;;
	; The page boundary isn't crossed, so no dummy read.
	LDY #1
	JSR Clockslide_29750 ; Wait (slightly less than) a frame so the VBlank flag gets set
	STA [$0050],Y
	LDA $2002	 ; The dummy read didn't occur, so bit 7 should be set.
	BPL TEST_DummyReads_BPLFail
	INC <ErrorCode 
	
	;;; Test 9 [Dummy Read Cycles]: STA ($3FF0),Y (where Y=62) dummy read is on the correct address ;;;
	LDY #$62
	JSR Clockslide_29750 ; Wait (slightly less than) a frame so the VBlank flag gets set
	STA [$0052],Y
	LDA $2002	 ; If bit 7 of A gets set, then $2002 was not read during the STA
	BMI TEST_DummyReads_BMIFail
	INC <ErrorCode 
	
	;;; Test A [Dummy Read Cycles]: LDA ($2002,X) does not dummy-read $2002 ;;;
	LDX #0
	JSR Clockslide_29750 ; Wait (slightly less than) a frame so the VBlank flag gets set
	LDA [$50,X]
	BPL TEST_DummyReads_BPLFail2 ; If bit 7 of A is set, then we pass the test. The dummy read was at $0050, which we can't test for.
	INC <ErrorCode 	
	
	;;; Test B [Dummy Read Cycles]: STA ($2002,X) does not dummy-read $2002 ;;;
	LDX #0
	JSR Clockslide_29780 ; Wait a frame so the VBlank flag gets set
	STA [$50,X]
	LDA $2002	 ; If bit 7 of A gets set, then $2002 was not read during the STA
	BPL TEST_DummyReads_BPLFail2 ; If bit 7 of A is set, then we pass the test. The dummy read was at $0050, which we can't test for.	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_FailPPUOpenBus:
	JSR ResetScroll
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_PPU_IO_Open_Bus:
	;;; Test 1 [PPU IO Register Open Bus]: Verify PPU IO Open Bus exists. ;;;
	; Don't worry, this this is remarkably simple.
	; Here's how PPU IO Open bus works.
	; The PPU IO bus is updated whenever the CPU writes to any PPU Register.

	JSR OAMDMAWithPage2
	
	LDX #0
	LDY #1
	LDA #$5A
	STA $2002 ; Address $2002 is read-only. This puts $5A on the ppu bus.
	TXA	  ; clear A for the test.
	LDA $2000 ; Address $2000 is write-only, so the value read is the value of the PPU bus. ($5A)
	CMP #$5A
	BNE TEST_FailPPUOpenBus
	INC <ErrorCode 
	
	;;; Test 2 [PPU IO Register Open Bus]: All PPU Registers update PPU IO Open Bus. ;;;
	; Writing to $2000 updates the PPU IO bus
	LDA <PPUCTRL_COPY
	STA $2000 ; this updates the PPU bus and changes nothing with the register... hopefully.
	TXA
	LDA $2001 ; read a different write-only register.
	CMP <PPUCTRL_COPY
	BNE TEST_FailPPUOpenBus
	
	; Writing to $2001 updates the PPU IO bus
	LDA <PPUMASK_COPY
	STA $2001
	TXA
	LDA $2000
	CMP <PPUMASK_COPY
	BNE TEST_FailPPUOpenBus

	; we've already tested writing to $2002
	
	; Writing to $2003 updates the PPU IO bus
	LDA #04
	STA $2003
	TXA
	LDA $2000
	CMP #04
	BNE TEST_FailPPUOpenBus
	
	; Writing to $2004 updates the PPU IO bus
	LDA #$FF
	STA $2004
	TXA
	LDA $2000
	CMP #$FF
	BNE TEST_FailPPUOpenBus
	
	; Writing to $2005 updates the PPU IO bus
	LDA $2002
	LDA #$00
	STA $2005
	TYA
	LDA $2000
	BNE TEST_FailPPUOpenBus
	
	; Writing to $2006 updates the PPU IO bus
	LDA $2002
	LDA #$20
	STA $2006
	TXA
	LDA $2000
	CMP #$20
	BNE TEST_FailPPUOpenBus
	
	; Writing to $2007 updates the PPU IO bus
	LDA #$24
	STA $2007
	TYA
	LDA $2000
	CMP #$24
	BNE TEST_FailPPUOpenBus2
	INC <ErrorCode 
	
	;;; Test 3 [PPU IO Register Open Bus]: Address $2002, bits 0 through 4 are open bus ;;;
	LDA $2002                ; reset the ppu's w latch. (not entirely needed, but good practice to do this before a write to $2006)
	LDA #$15                 ; A = $15
	STA $2006                ; The ppu IO bus is now $15 (%0001 1001)
	LDA $2002                ; reading from $2002 only affects the upper 3 bits of the ppu IO bus, so you will see the previous contents of bits 0 through 4. (%xxx1 1001)
	AND #$1F                 ; Mask away the upper 3 bits. (%0001 1001)
	CMP #$15                 ; Since reading from $2002 gives you the ppu's IO open bus data for bits 0 through 4, we should see that A = $15.
	BNE TEST_FailPPUOpenBus2 ; Otherwise, fail the test.
	INC <ErrorCode 
	JSR ResetScroll
	
	;;; Test 4 [PPU IO Register Open Bus]: The upper 3 bits of the PPU IO bus is updated by reads of $2002. ;;;
	JSR WaitForVBlank        ; this clears the vblank flag.
	LDA #$FF                 ; A = $FF
	STA $2002                ; The ppu IO bus = $FF
	LDA $2002                ; Reading $2002 only updates the upper 3 bits of the ppu IO open bus. (the upper 3 bits are all zero in this instance)
	LDA $2000                ; Read a write-only register to get the ppu IO open bus value. (%0001 1111)
	CMP #$1F                 ; Check if A = $1F.
	BNE TEST_FailPPUOpenBus2 ; Otherwise, fail the test.

	LDA <$50	; This value will be $00 if you are running [PPU IO Register Open Bus], but $01 if you are running [Dummy Write Cycles], which re-runs this test to verify the ppu bus works as a prerequisite.
	            ; We don't need to check if the ppu IO open bus decays for that test, so we can skip that.
	BNE TEST_PPU_Open_Bus_SkipDecayTest
	INC <ErrorCode 

	
	;;; Test 5 [PPU IO Register Open Bus]: The PPU IO bus decays. ;;;
	; Since having bits decay is analogue behavior, you're probably going to need to "fake" this.
	; To make a long story short, if nothing updates the PPU IO bus, then the bits *eventually* decay to 0's.
	; Emphasis on *eventually* because that's the inconsistent part on real hardware.
	; There's no "logic" determining how long the bits should persist before decaying on real hardware, and this test is known to fail on hardware briefly after powering on the console.
	; - The bits tend to decay faster the warmer the PPU is, though I'm not checking for that here.
	; There's multiple ways to emulate this behavior, but I recommend making your implementation deterministic, rather than throwing random numbers around. (or at least make the RNG seeded?)
	;
	; I think the simplest approach is to give each bit of the ppu IO bus an integer that ticks down every ppu cycle.
	; Then whenever any bits of the ppu IO bus are updated, you initialize the integer for that bit with *some constant* (or add randomness if you prefer.)
	; - since this is analogue behavior, there is no "canonical" value for what you should initialize the integer with, though I recommend it takes somewhere between 5 and 30 frames to hit 0.
	LDA #$FF
	STA $2002                           ; Load the ppu IO bus with $FF. (all bits set.)
	LDX #120                            ; X = 120
TEST_PPU_Open_Bus_120FrameStall:        ; wait approximately two seconds.
	JSR Clockslide_29780	            ; stall for approximately 1 frame.
	DEX                                 ; Decrement X
	BNE TEST_PPU_Open_Bus_120FrameStall ; Loop until X = 0;
	LDA $2000                           ; Read a write-only register to get the ppu IO open bus value. It should be all zeroes, as there was more than enough time for all the bits to decay.
	BNE TEST_FailPPUOpenBus2            ; If any bits are still set, fail the test.

	;; END OF TEST ;;
TEST_PPU_Open_Bus_SkipDecayTest:
	JSR WaitForVBlank
	JSR ResetScroll
	LDA #01
	RTS
;;;;;;;
TEST_FailPPUOpenBus2:
	JSR ResetScroll
	JMP TEST_Fail

TEST_DummyWritePrep_PPUADDR2DFA: ; This exists to save bytes
	JSR SetPPUADDRFromWord
	.byte $2D, $FA
	LDA #$2D
	STA $2002 ; Set the PPU IO bus value to 2D
	RTS
;;;;;;;

TEST_DummyWritePrep_2E: ; This exists to save bytes
	JSR TEST_DummyWritePrep_PPUADDR2DFA ; just leech off this to save bytes.
	LDA #$2E
	STA $2002 ; Set the PPU IO bus value to 26
	RTS
;;;;;;;

TEST_DummyWrites:
	; Special thanks to bisqwit and blargg for creating a test for dummy writes. (I'm pretty much just doing what they did.)
	; Consider the ASL instruction.
	; This is a "Read-Modify-Write" instruction, for it does the following:
	; Read target address, modify the value, and write it back.
	; But that's not the whole story, as this instruction has "Dummy Writes". (Indexed instructions also have dummy reads in addition to dummy writes)
	; Consider ASL $0400. Let's see every cycle of this instruction.
	; 1: fetch opcode 
	; 2: fetch low byte
	; 3: fetch high byte
	; 4: Read $0400.
	; 5: Write the value back to $0400, then do the operation on this value. (arithmetic shift left)
	; 6: Write this new value to $0400.
	;
	; Focus on cycle 5. That's the dummy write.
	
	;;; Test 1 [Dummy Write Cycles]: Verify PPU IO Open Bus exists. ;;;
	; This Dummy Write test relies on PPU IO Open Bus, so if it's not emulated we cannot check for dummy writes accurately.
	LDA #1
	STA <$50				; The PPU_Open_Bus test uses address $50 to skip the decay test, since that's not needed here.
	JSR TEST_PPU_IO_Open_Bus; It feels pretty silly running another test inside this test.
	LDX #1					; But hey, it saves on bytes.
	STX <ErrorCode		; reset the current sub test, as running TEST_PPU_Open_Bus changed it.
	CMP #$01				
	BNE TEST_FailPPUOpenBus2
	INC <ErrorCode 
	
	; Here's how the test works.
	; Prep the PPU IO bus with a specific value, usually $2D or $2E.
	; RMW $2006. Read $2006 (PPU IO open bus), Dummy Write $2006 and modify value read, write $2006 again.
	; If we know where the writes will take the 'v' register, then we can simply read $2007 twice after this test to verify the dummy writes occurred.
	
	; for example: INC $2006
	; 1: fetch opcode 
	; 2: fetch low byte
	; 3: fetch high byte
	; 4: Read $2006. (address $2006 is write-only, so we read the PPU IO bus: #$2D)
	; 5: Write #$2D to $2006, then do the operation on this value. (INC #$2D = #$2E)
	; 6: Write #$2E to $2006. The VRAM address is now $2D26	
	
	; Let's make some preparations...
	JSR ResetScrollAndWaitForVBlank
	
	; Let me explain this subroutine real quick.
	; The return address is modified inside this subroutine, so it returns to the byte after the terminator.
	; Basically, WriteToPPUADDRWithByte will read the two bytes after it, and store them to $2006, then the third byte is stored at $2007.
	; Then, if the following byte if $FF (the terminator), exit the subroutine. Otherwise, grab the next 3 bytes and do it again.
	JSR WriteToPPUADDRWithByte
	.byte $2D, $5A, $60 ; VRAM[$2D5A] = $5A
	.byte $2D, $5B, $5C ; VRAM[$2D5B] = $5C
	.byte $2D, $16, $F1 ; VRAM[$2D16] = $F1
	.byte $2D, $96, $7E ; VRAM[$2D96] = $7E
	.byte $2D, $2C, $11 ; VRAM[$2D2C] = $11
	.byte $2D, $2E, $22 ; VRAM[$2D2E] = $22
	
	.byte $2E, $5C, $8D ; VRAM[$2E5C] = $8D
	.byte $2E, $5D, $A5 ; VRAM[$2E5D] = $A5
	.byte $2E, $17, $F0 ; VRAM[$2E17] = $F0
	.byte $2E, $97, $36 ; VRAM[$2E97] = $36
	.byte $2E, $2D, $98 ; VRAM[$2E25] = $98
	.byte $2E, $2F, $4F ; VRAM[$2E27] = $4F
	.byte $FF ; Terminator.
	; WriteToPPUADDRWithByte will return here:
	JSR ResetScrollAndWaitForVBlank

	;;; Test 2 [Dummy Write Cycles]: See if Read-Modify-Write instructions write to $2006 twice. ;;;
	JSR TEST_DummyWritePrep_PPUADDR2DFA ; v = 2DFA, PpuBus = $2D
	ASL $2006							; v = 2D5A
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$60
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_PPUADDR2DFA ; v = 2DFA, PpuBus = $2D
	SEC
	ROL $2006							; v = 2D5B
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$5C
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_PPUADDR2DFA ; v = 2DFA, PpuBus = $2D
	LSR $2006							; v = 2D16
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$F1
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_PPUADDR2DFA ; v = 2DFA, PpuBus = $2D
	SEC
	ROR $2006							; v = 2D96
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$7E
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_PPUADDR2DFA ; v = 2DFA, PpuBus = $2D
	DEC $2006							; v = 2D2C
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$11 ;
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_PPUADDR2DFA ; v = 2DFA, PpuBus = $2D
	INC $2006							; v = 2D2E
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$22 ;
	BNE TEST_FailDummyWrites
	INC <ErrorCode 
	JMP TEST_DummyWritesPt2
;;;;;;;
TEST_FailDummyWrites:
	JSR ResetScroll
	JMP TEST_Fail
TEST_DummyWritesPt2:
	JSR ResetScrollAndWaitForVBlank
	;;; Test 3 [Dummy Write Cycles]: See if Read-Modify-Write instructions with X indexing write to $2006 twice. ;;;
	LDX #6
	JSR TEST_DummyWritePrep_2E ; v = 2DFA, PpuBus = $2E
	ASL $2000,X			       ; v = 2E4C
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$8D
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_2E ; v = 2DFA, PpuBus = $2E
	SEC
	ROL $2000,X			       ; v = 2E4D
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$A5
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_2E ; v = 2DFA, PpuBus = $2E
	LSR $2000,X			       ; v = 2E13
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$F0
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_2E ; v = 2DFA, PpuBus = $2E
	SEC
	ROR $2000,X			       ; v = 2E93
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$36
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_2E ; v = 2DFA, PpuBus = $2E
	DEC $2000,X			       ; v = 2E25
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$98 ;
	BNE TEST_FailDummyWrites
	
	JSR TEST_DummyWritePrep_2E ; v = 2DFA, PpuBus = $2E
	INC $2000,X			       ; v = 2E27
	JSR DoubleLDA2007 ; Read from VRAM
	CMP #$4F ;
	BNE TEST_FailDummyWrites
	
	;; END OF TEST ;;
	JSR ResetScroll
	LDA #01
	RTS
;;;;;;;

RTS_If_Running_All_Tests:	; The following tests should not draw anything on screen if we're running the automatically-run-all-tests mode.
	LDA <RunningAllTests
	BEQ RTS_If_Running_All_Tests_Continue ; skip printing stuff on screen if we're running all tests right now.
	PLA
	PLA
	LDA #01
	RTS
RTS_If_Running_All_Tests_Continue:
	RTS
;;;;;;;

TEST_PowerOnState_CPU_RAM:
	;;; Test 1 [CPU RAM Power On State]: Print the values recorded at power on ;;;
	JSR RTS_If_Running_All_Tests ; If running all tests automatically, skip drawing stuff on screen. This isn't actually testing anything anyway.
	JSR ClearNametableFrom2240
	JSR ResetScrollAndWaitForVBlank
	JSR Print32Bytes
	.word $2244
	.word PowerOnRAM
	JSR ResetScroll
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;	

TEST_PowerOnState_PPU_RAM:
	;;; Test 1 [PPU RAM Power On State]: Print the values recorded at power on ;;;
	JSR RTS_If_Running_All_Tests ; If running all tests automatically, skip drawing stuff on screen. This isn't actually testing anything anyway.
	JSR ClearNametableFrom2240
	JSR ResetScrollAndWaitForVBlank
	JSR Print32Bytes
	.word $2244
	.word PowerOnVRAM
	JSR ResetScroll
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;	

TEST_PowerOnState_PPU_Palette:
	;;; Test 1 [Palette RAM Power On State]: Print the values recorded at power on ;;;
	JSR RTS_If_Running_All_Tests ; If running all tests automatically, skip drawing stuff on screen. This isn't actually testing anything anyway.
	JSR ClearNametableFrom2240
	JSR ResetScrollAndWaitForVBlank
	JSR Print32Bytes
	.word $2244
	.word PowerOnPalette
	JSR ResetScroll
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;	

TEST_PowerOnState_PPU_ResetFlag:
	;;; Test 1 [PPU Reset Flag]: Print the value recorded at power on ;;;
	JSR ClearNametableFrom2240

	LDA PowerOnTest_PPUReset
	CMP #1
	BNE TEST_PowerOnState_PPU_Res_No

	JSR PrintTextCentered
	.word $2252
	.byte "Reset Flag Detected!", $FF
	JSR ResetScroll
	RTS
	
TEST_PowerOnState_PPU_Res_No:
	JSR PrintText
	.word $2245
	.byte "No Reset Flag Detected!", $FF
	JSR ResetScroll
	RTS
;;;;;;;

TEST_PowerOnState_CPU_Registers:
	;;; Test 1 [CPU Registers Power On State]: Print the values recorded at power on ;;;
	
	;LDA <RunningAllTests ; Commented out because this is no longer a pass/fail test. This doesn't run in the all-test mode now.
	;BNE TEST_PowerOnState_CPU_Reg_Skip
	
	JSR ClearNametableFrom2240
	JSR ResetScrollAndWaitForVBlank
	LDA #0
	STA <dontSetPointer
	
	JSR PrintText
	.word $2252
	.byte "A ", $FF
	LDA PowerOn_A
	JSR PrintByte
	
	JSR PrintText
	.word $2272
	.byte "X ", $FF
	LDA PowerOn_X
	JSR PrintByte
	
	JSR PrintText
	.word $2292
	.byte "Y ", $FF
	LDA PowerOn_Y
	JSR PrintByte

	JSR ResetScrollAndWaitForVBlank

	JSR PrintText
	.word $22A6
	.byte "Stack Pointer ", $FF
	LDA PowerOn_SP
	JSR PrintByte
	
	JSR PrintText
	.word $22C4
	.byte "Processor flags ", $FF
	LDA PowerOn_P
	JSR PrintByte
	JSR ResetScroll

TEST_PowerOnState_CPU_Reg_Skip:
	;; END OF TEST ;;
	LDA #1 
	RTS
;;;;;;;

; These upcoming subroutines are used in the individual opcode tests for the unofficial instructions.

TEST_VerifyInstructionIsOneByte:	; Write the following to address $5C0: [opcode] $60, $C8, $60
	LDA <Copy_A ; the opcode
	STA $5C0
	LDA #$60
	STA $5C1
	STA $5C3
	LDA #Reserved_C8	; It's just the value $C8
	STA $5C2
	LDA #$50
	STA <Reserved_C8
	STA <Reserved_C8+1
	LDX #0
	LDY #0
	JSR $5C0
	CPY #0
	BNE FAIL_WrongInstructionSize
	LDA <Copy_A ; the opcode
	RTS
;;;;;;;

TEST_VerifyInstructionIsTwoByte: ; Write the following to address $5C0: [opcode] $C8, $60
	LDA <Copy_A ; the opcode
	STA $5C0
	LDA #Reserved_C8	; It's just the value $C8
	STA $5C1
	LDA #$60
	STA $5C2
	LDA #$50
	STA <Reserved_C8
	STA <Reserved_C8+1
	LDX #0
	LDY #0
	JSR $5C0
	CPY #0
	BNE FAIL_WrongInstructionSize
	LDA <Copy_A ; the opcode
	RTS
;;;;;;;
	
TEST_VerifyInstructionIsThreeByte: ; Write the following to address $5C0: TXS, STX $7FF, LDX #0, [opcode], INY, INY, LDX $7FF, TXS, RTS. If those INY instructions get executed, the instruction was the wrong size. 
	LDX #0
TEST_VerifyInstructionIsThreeLoop:
	LDA TEST_UnOp_ThreeByte_RamFunc, X
	STA $5C0,X
	INX
	CPX #$E
	BNE TEST_VerifyInstructionIsThreeLoop
	LDA <Copy_A ; the opcode
	STA $5C6
	LDA #$50
	STA <Reserved_C8
	STA <Reserved_C8+1
	LDX #0
	LDY #0
	JSR $5C0
	CPY #0
	BNE FAIL_WrongInstructionSize
	LDA <Copy_A ; the opcode
	RTS
;;;;;;;

FAIL_WrongInstructionSize:	; We need to pull 4 different return addresses off the stack.
	LDX #8
	PLA
	DEX
	BNE FAIL_WrongInstructionSize+2
	LDA #2	; Error code 0.
	RTS

TEST_UnOp_ThreeByte_RamFunc:
	TSX
	STX $7FF
	LDX #0
	NOP
	INY
	INY
	LDX $7FF
	TXS
	RTS
;;;;;;


TEST_UnOp_RamFunc: ; this gets copy/pasted into RAM at address $0580
	NOP	; These can be replaced with a JSR instruction.
	NOP	; Certain operations have different behavior if a DMA occurs in the 2nd to last cycle.
	NOP	; So those instructions might put a JSR here to set things up and precisely time time a DMA. 
	LDY <Test_UnOp_Y
	TSX			; Some unofficial instructions modify the stack pointer
	STX <Copy_SP; make a copy of the stack pointer
	LDX <Test_UnOp_SP
	TXS	
	LDX <Copy_X ; restore X for the test.
	LDA <Test_UnOp_FlagsInit
	PHA
	LDA <Test_UnOp_A	
	PLP	; Get initial flags ready for the test.
TEST_UnOp_RamFuncTest: ; Ram Function TEST
	NOP	; Overwrite this with the test.
	NOP	; Overwrite this with the test.
	NOP	; Overwrite this with the test.
	PHA
	PHP	; push the flags from the test
	PLA ; Pull the status flags off into A
	AND #$CF ; mask away the B and T flag, which is set by PHP
	STA <Copy_Flags	; and store the flags here for later
	PLA
	STA <Copy_A  ; Store A
	STX <Copy_X	 ; Store X
	TSX
	STX <Copy_SP2; Store Stack Pointer
	STY <Copy_Y	 ; Store Y
	LDX <Copy_SP; Fix the stack pointer in case it was modified.
	TXS
	LDX <Copy_X ; restore X for the test results.
	RTS
TEST_UnOp_RamFuncEnd:
;;;;;;;;;;;;;;;;;;;;;
; It's a bit cursed to be creating constants here, but labels need to be defined before you can use them to create constants.
UnOpTest_Opcode = $0580+(TEST_UnOp_RamFuncTest-TEST_UnOp_RamFunc)
UnOpTest_Operand = UnOpTest_Opcode+1
UnOpTest_Operand2 = UnOpTest_Opcode+2
;;;;;;;	
TEST_UnOp_Setup:
	; The tests of the Unofficial Instructions will be using this function to set everything up.
	; Copy/Paste the test function into RAM.
	PHA
	LDX #0
TEST_UnOp_SetupLoop:
	LDA TEST_UnOp_RamFunc, X
	STA $580, X
	INX
	CPX #(TEST_UnOp_RamFuncEnd-TEST_UnOp_RamFunc)
	BNE TEST_UnOp_SetupLoop
	PLA
	STA UnOpTest_Opcode
	RTS
;;;;;;;
TEST_UnOp_SetupByAddressingMode:
	; Setting up RAM for the test!
	; The goal: around address $580, we have the code to run the test, but the operands are currently EA EA
	; This function will determine the addressing mode of the test based on the value of the opcode (The A Register)
	; Then a jump table is used to set up the operands of the test around $580.
	; For instance, if you want to test LDA $0500, it will jump to TEST_UnOp_SetupAddressingMode_Absolute
	; ... where the values $00 and $05 will be stored in the operands of the test.
	; Suppose the test is LDA $0500, X. The value stored will be ($0500-X) so the X offset would reach the correct byte. 
	; For zero page instructions, the second operand byte is intentionally left as a NOP.
	;
	; NOTE: These tests assume you have correct implementation of the various addressing modes.
	; In other words, the (indirect), Y tests will always use the exact same operands (always using Test_UnOp_IndirectPointerLo)
	; And the offset for (indirect, X)  test will always land on Test_UnOp_IndirectPointerLo
	
	STA <$FF
	STX <$FD
	; Determine the addressing mode of this instruction by examining the lower 6 bits.	
	; Assume A is the opcode
	STA <$02 ; 2 = opcode
	; get lower 5 bits.
	AND #$1F
	; store this in a temp location
	STA <$03 ; 3 = lower 5 bits of opcode.
	; check if we need to flip from an X offset to a Y offset;
	AND #$17
	CMP #$17
	BNE Test_UnOp_DontFlipXtoY
	LDA <$02 ; A = opcode
	AND #$C0 ; A = upper 2 bits of opcode
	CMP #$80 ; ; if only bit 7 is set, flip X to Y
	BNE Test_UnOp_DontFlipXtoY
	LDA <$03
	AND #$1E
	STA <$03	
Test_UnOp_DontFlipXtoY:
	LDA <$03
	ASL A
	TAX
	LDA Test_UnOp_SetupJumpTable,X
	STA <$0
	LDA Test_UnOp_SetupJumpTable+1,X
	STA <$1
	LDA <$FF
	LDX <$FD
	JMP [$0000]
	
Test_UnOp_SetupJumpTable:
	.word TEST_UnOp_SetupAddrMode_Immediate  ; 0 - Immediate
	.word TEST_Fail							 ; 1 - N/A
	.word TEST_UnOp_SetupAddrMode_Immediate  ; 2 - Immediate
	.word TEST_UnOp_SetupAddrMode_IndX  	 ; 3 - (Indirect, X)
	.word TEST_UnOp_SetupAddrMode_ZP 		 ; 4 - ZeroPage
	.word TEST_Fail							 ; 5 - N/A
	.word TEST_Fail							 ; 6 - N/A
	.word TEST_UnOp_SetupAddrMode_ZP 		 ; 7 - ZeroPage
	.word TEST_Fail							 ; 8 - N/A
	.word TEST_UnOp_SetupAddrMode_Immediate  ; 9 - Immediate
	.word TEST_Fail							 ; A - N/A
	.word TEST_UnOp_SetupAddrMode_Immediate  ; B - Immediate
	.word TEST_UnOp_SetupAddrMode_Abs  		 ; C - Absolute
	.word TEST_Fail							 ; D - N/A
	.word TEST_Fail							 ; E - N/A
	.word TEST_UnOp_SetupAddrMode_Abs  		 ; F - Absolute
	.word TEST_Fail							 ; 10- N/A
	.word TEST_Fail							 ; 11- N/A
	.word TEST_Fail							 ; 12- N/A (HLT is tested elsewhere)
	.word TEST_UnOp_SetupAddrMode_IndY  	 ; 13- (Indirect), Y
	.word TEST_UnOp_SetupAddrMode_ZPX		 ; 14- ZeroPage, X
	.word TEST_Fail							 ; 15- N/A
	.word TEST_UnOp_SetupAddrMode_ZPY		 ; 16- ZeroPage, Y !! Not always the case for the official instructions, but it's convenient for this jump table.
	.word TEST_UnOp_SetupAddrMode_ZPX		 ; 17- ZeroPage, X (or Y if bit 7 is set and bit 6 is not)
	.word TEST_Fail							 ; 18- N/A
	.word TEST_Fail							 ; 19- N/A
	.word TEST_UnOp_SetupAddrMode_Implied    ; 1A- Implied
	.word TEST_UnOp_SetupAddrMode_AbsY 		 ; 1B- Absolute, Y
	.word TEST_UnOp_SetupAddrMode_AbsX 		 ; 1C- Absolute, X
	.word TEST_Fail							 ; 1D- N/A
	.word TEST_UnOp_SetupAddrMode_AbsY 		 ; 1E- Absolute, Y !! Not always the case for the official instructions, but we don't care about that here.
	.word TEST_UnOp_SetupAddrMode_AbsX 		 ; 1F- Absolute, X (or Y if bit 7 is set and bit 6 is not)


TEST_UnOp_SetupAddrMode_Implied:
	; I don't think there are any implied unofficial instructions, so uh... I guess we'll just ignore this label.

TEST_UnOp_SetupAddrMode_Immediate:
	LDA Test_UnOp_ValueAtAddressForTest	; Load the operand of the immediate instruction
	STA UnOpTest_Operand				; and store it in RAM 1 byte after where we stored the opcode.
	JSR TEST_VerifyInstructionIsTwoByte ; Also verify the length of the instruction.
	RTS

TEST_UnOp_SetupAddrMode_IndX:
	STX <Copy_X
	LDA #Test_UnOp_IndirectPointerLo
	SEC
	SBC <Copy_X
	STA UnOpTest_Operand
	LDA <Test_UnOp_OperandTargetAddrHi
	STA <Test_UnOp_IndirectPointerHi
	LDA <Test_UnOp_OperandTargetAddrLo
	STA <Test_UnOp_IndirectPointerLo
	LDA <Test_UnOp_ValueAtAddressForTest
	LDY #0
	STA [Test_UnOp_ExpectedResultAddrLo],Y
	LDY <Copy_Y
	JSR TEST_VerifyInstructionIsTwoByte
	RTS

TEST_UnOp_SetupAddrMode_IndY:
	;;; Set up the test for (Indirect), Y addressed ;;;
	LDA #Test_UnOp_IndirectPointerLo
	STA UnOpTest_Operand	
	STY <Copy_Y
	LDA <Test_UnOp_OperandTargetAddrHi
	STA <Test_UnOp_IndirectPointerHi
	LDA <Test_UnOp_OperandTargetAddrLo
	SEC
	SBC <Copy_Y	
	STA Test_UnOp_IndirectPointerLo
	BCS TEST_UnOp_IndY_DontDecHigh
	DEC <Test_UnOp_IndirectPointerHi
TEST_UnOp_IndY_DontDecHigh	
	LDA <Test_UnOp_ValueAtAddressForTest
	LDY #0
	STA [Test_UnOp_ExpectedResultAddrLo],Y
	LDY <Copy_Y
	JSR TEST_VerifyInstructionIsTwoByte
	RTS

TEST_UnOp_SetupAddrMode_ZP:
	;;; Set up the test for Zero Page addressed ;;;
	LDA <Test_UnOp_OperandTargetAddrLo
	; Only ever test from $50 to $5F
	AND #$0F
	ORA #$50
	STA UnOpTest_Operand
	STA <Test_UnOp_ExpectedResultAddrLo; Modify the pointers
	STA <Test_UnOp_OperandTargetAddrLo ; Modify the pointers
	LDA #0
	STA <Test_UnOp_ExpectedResultAddrHi; Modify the pointers
	STA <Test_UnOp_OperandTargetAddrHi; Modify the pointers
	LDA <Test_UnOp_ValueAtAddressForTest; Load the initial value for the test.
	STY <Copy_Y
	LDY #0
	STA [Test_UnOp_OperandTargetAddrLo],Y
	STA [Test_UnOp_ExpectedResultAddrLo],Y
	LDY <Copy_Y
	JSR TEST_VerifyInstructionIsTwoByte
	RTS

TEST_UnOp_SetupAddrMode_ZPX:
	;;; Set up the test for Zero Page addressed ;;;
	STX <Copy_X
	LDA <Test_UnOp_OperandTargetAddrLo
	; Only ever test from $50 to $5F
	AND #$0F
	ORA #$50
	STA <Test_UnOp_ExpectedResultAddrLo; Modify the pointers
	SEC
	SBC <Copy_X	
	STA UnOpTest_Operand
	STA <Test_UnOp_OperandTargetAddrLo ; Modify the pointers
	LDA #0
	STA <Test_UnOp_ExpectedResultAddrHi; Modify the pointers
	STA <Test_UnOp_OperandTargetAddrHi; Modify the pointers
	LDA <Test_UnOp_ValueAtAddressForTest; Load the initial value for the test.
	STY <Copy_Y
	LDY #0
	STA [Test_UnOp_ExpectedResultAddrLo],Y
	LDY <Copy_Y
	JSR TEST_VerifyInstructionIsTwoByte
	RTS

TEST_UnOp_SetupAddrMode_ZPY:
	;;; Set up the test for Zero Page addressed ;;;
	STY <Copy_Y
	LDA <Test_UnOp_OperandTargetAddrLo
	; Only ever test from $50 to $5F
	AND #$0F
	ORA #$50
	STA <Test_UnOp_ExpectedResultAddrLo; Modify the pointers
	SEC
	SBC <Copy_Y	
	STA UnOpTest_Operand
	STA <Test_UnOp_OperandTargetAddrLo ; Modify the pointers
	LDA #0
	STA <Test_UnOp_ExpectedResultAddrHi; Modify the pointers
	STA <Test_UnOp_OperandTargetAddrHi; Modify the pointers
	LDA <Test_UnOp_ValueAtAddressForTest; Load the initial value for the test.
	LDY #0
	STA [Test_UnOp_ExpectedResultAddrLo],Y
	LDY <Copy_Y
	JSR TEST_VerifyInstructionIsTwoByte
	RTS
;;;;;;;
TEST_UnOp_SetupAddrMode_Abs:
	;;; Set up the test for Absolute addressed ;;;
	LDA <Test_UnOp_OperandTargetAddrLo
	STA UnOpTest_Operand
	LDA <Test_UnOp_OperandTargetAddrHi
	STA UnOpTest_Operand2
	LDA <Test_UnOp_ValueAtAddressForTest
	STY <Copy_Y
	LDY #0
	STA [Test_UnOp_OperandTargetAddrLo],Y
	STA [Test_UnOp_ExpectedResultAddrLo],Y
	LDY <Copy_Y
	JSR TEST_VerifyInstructionIsThreeByte
	RTS
;;;;;;;
TEST_UnOp_SetupAddrMode_AbsX:
;;; Set up the test for Absolute, X addressed ;;;
	STX <Copy_X
	LDA <Test_UnOp_OperandTargetAddrHi
	STA UnOpTest_Operand2
	LDA <Test_UnOp_OperandTargetAddrLo
	SEC
	SBC <Copy_X	
	STA UnOpTest_Operand
	BCS TEST_UnOp_AbsX_DontDecHigh
	DEC UnOpTest_Operand2
TEST_UnOp_AbsX_DontDecHigh	
	LDA <Test_UnOp_ValueAtAddressForTest
	STY <Copy_Y
	LDY #0
	STA [Test_UnOp_OperandTargetAddrLo],Y
	STA [Test_UnOp_ExpectedResultAddrLo],Y
	LDY <Copy_Y
	JSR TEST_VerifyInstructionIsThreeByte
	RTS
TEST_UnOp_SetupAddrMode_AbsY:
	STY <Copy_Y
	LDA <Test_UnOp_OperandTargetAddrHi
	STA UnOpTest_Operand2
	LDA <Test_UnOp_OperandTargetAddrLo
	SEC
	SBC <Copy_Y	
	STA UnOpTest_Operand
	BCS TEST_UnOp_AbsY_DontDecHigh
	DEC UnOpTest_Operand2
TEST_UnOp_AbsY_DontDecHigh	
	LDA <Test_UnOp_ValueAtAddressForTest
	LDY #0
	STA [Test_UnOp_OperandTargetAddrLo],Y
	STA [Test_UnOp_ExpectedResultAddrLo],Y
	LDY <Copy_Y
	JSR TEST_VerifyInstructionIsThreeByte
	RTS
;;;;;;;

TEST_PrepAXYForTest:
	LDX <Test_UnOp_X
	LDY <Test_UnOp_Y
	LDA <Test_UnOp_A
	RTS
;;;;;;;

TEST_UnOpRunTest:
	JSR TEST_PrepAXYForTest	; Set up X and Y for the indexing offsets.
	LDA <$FF ; the opcode
	JSR TEST_UnOp_SetupByAddressingMode ; Set up the operands around $580
	JSR TEST_PrepAXYForTest	; Set up A, X, and Y for the initial values of the test.
	STA <Copy_A
	STX <Copy_X
	JSR $0580	; Run the test!
	RTS
;;;;;;;

Test_UnOpEvaluateResults:
	LDY #0
	LDA [Test_UnOp_ExpectedResultAddrLo],Y
	CMP <Test_UnOp_ValueAtAddressResult
	BNE FAIL_UnOpTest ; Error code 1: The result at the expected address was incorrect
	INC <ErrorCode
Test_UnOpEvaluateResults_StartA:
	LDA <Copy_A
	CMP <Test_UnOp_CMP
	BNE FAIL_UnOpTest ; Error code 2: The result of the A register was incorrect
	INC <ErrorCode
	LDX <Copy_X
	CPX <Test_UnOp_CPX
	BNE FAIL_UnOpTest ; Error code 3: The result of the X register was incorrect
	INC <ErrorCode
	LDY <Copy_Y
	CPY <Test_UnOp_CPY
	BNE FAIL_UnOpTest ; Error code 4: The result of the Y register was incorrect
	INC <ErrorCode
	LDA <Copy_Flags
	CMP <Test_UnOp_CM_Flags
	BNE FAIL_UnOpTest ; Error code 5: The result of the flags were incorrect
	RTS ; Pass!
FAIL_UnOpTest:
	PLA	; Pull of the Return Address
	PLA	;
	PLA
	PLA
	JMP TEST_Fail ; and fail the test.
	
Test_UnOpEvaluateResultsIncludingStackPointer:
	LDY #0
	LDA [Test_UnOp_ExpectedResultAddrLo],Y
	CMP <Test_UnOp_ValueAtAddressResult
	BNE FAIL_UnOpTest ; Error code 1: The result at the expected address was incorrect
	INC <ErrorCode
	LDA <Copy_A
	CMP <Test_UnOp_CMP
	BNE FAIL_UnOpTest ; Error code 2: The result of the A register was incorrect
	INC <ErrorCode
	LDX <Copy_X
	CPX <Test_UnOp_CPX
	BNE FAIL_UnOpTest ; Error code 3: The result of the X register was incorrect
	INC <ErrorCode
	LDY <Copy_Y
	CPY <Test_UnOp_CPY
	BNE FAIL_UnOpTest ; Error code 4: The result of the Y register was incorrect
	INC <ErrorCode
	LDA <Copy_Flags
	CMP <Test_UnOp_CM_Flags
	BNE FAIL_UnOpTest ; Error code 5: The result of the flags were incorrect
	INC <ErrorCode
	LDA <Copy_SP2
	CMP <Test_UnOp_CPS
	BNE FAIL_UnOpTest ; Error code 6: The result of the stack pointer was incorrect
	RTS ; Pass!

TEST_RunTest_AddrInitAXYF:
	;.word TargetAddress
	;.byte Initial, A, X, Y, Flags
	;.word ResultAddress
	;.byte result, r_A, r_X, r_Y, r_Flags
	STA <$FF
	JSR CopyReturnAddressToByte0
	LDY #0
	LDX #0
TEST_AddrInitAXYF_PreLoop:
	LDA [$0000],Y
	STA <Test_UnOp_OperandTargetAddrLo,X
	INY
	INX
	CPX #7 ; Set up $20 through $26
	BNE TEST_AddrInitAXYF_PreLoop
	LDX #0
TEST_AddrInitAXYF_PreLoop2:
	LDA [$0000],Y
	STA <Test_UnOp_ExpectedResultAddrLo,X
	INY
	INX
	CPX #7 ; Set up $28 through $2E
	BNE TEST_AddrInitAXYF_PreLoop2
	; With the variables all set up, let's prep the test:
	JSR FixRTS
	JSR TEST_UnOpRunTest
	; Evaluating the test.
	LDA <initialSubTest
	STA <ErrorCode	
	JSR Test_UnOpEvaluateResults
	; If you made it this far, we passed this test!
	; (not necessarily the entire suite, but this specific test, at least)
	LDA UnOpTest_Opcode ; reset this value before the next test, assuming another one follows
	RTS
;;;;;;;

TEST_RunTest_AddrInitAXYFS:
	;.word TargetAddress
	;.byte Initial, A, X, Y, Flags, StackPointer
	;.word ResultAddress
	;.byte result, r_A, r_X, r_Y, r_Flags, r_StackPointer
	STA <$FF
	JSR CopyReturnAddressToByte0
	LDY #0
	LDX #0
TEST_AddrInitAXYFS_PreLoop:
	LDA [$0000],Y
	STA <Test_UnOp_OperandTargetAddrLo,X
	INY
	INX
	CPX #16 ; Set up $28 through $2F
	BNE TEST_AddrInitAXYFS_PreLoop
	; With the variables all set up, let's prep the test:
	JSR FixRTS
	JSR TEST_UnOpRunTest
	JSR AXYFS_IgnoreStackPointer
	; Evaluating the test.
	LDA <initialSubTest
	STA <ErrorCode	
	JSR Test_UnOpEvaluateResultsIncludingStackPointer
	; If you made it this far, we passed this test!
	; (not necessarily the entire suite, but this specific test, at least)
	LDA UnOpTest_Opcode ; reset this value before the next test, assuming another one follows
	RTS
;;;;;;;

	
TEST_RunTest_ImmOperandAXYF:
	STA <$FF
	JSR CopyReturnAddressToByte0
	LDY #0
	LDX #0
TEST_ImmOperandAXYF_PreLoop:
	LDA [$0000],Y
	STA <Test_UnOp_ValueAtAddressForTest,X
	INY
	INX
	CPX #5 ; Set up $22 through $26
	BNE TEST_ImmOperandAXYF_PreLoop
	LDX #0
TEST_ImmOperandAXYF_PreLoop2:
	LDA [$0000],Y
	STA <Test_UnOp_CMP,X
	INY
	INX
	CPX #4 ; Set up $22 through $26
	BNE TEST_ImmOperandAXYF_PreLoop2
	JSR FixRTS
	JSR TEST_UnOpRunTest
	LDA #2
	STA <ErrorCode	
	JSR Test_UnOpEvaluateResults_StartA
	; If you made it this far, we passed this test!
	; (not necessarily the entire suite, but this specific test, at least)
	LDA UnOpTest_Opcode ; reset this value before the next test, assuming another one follows
	RTS
;;;;;;;

;Test_UnOp_OperandTargetAddrLo = $20
;Test_UnOp_OperandTargetAddrHi = $21
;Test_UnOp_ValueAtAddressForTest = $22
;Test_UnOp_A = $23
;Test_UnOp_X = $24
;Test_UnOp_Y = $25
;Test_UnOp_FlagsInit = $26
;Test_UnOp_SP = $27
;Test_UnOp_ExpectedResultAddrLo = $28
;Test_UnOp_ExpectedResultAddrHi = $29
;Test_UnOp_ValueAtAddressResult = $2A
;Test_UnOp_CMP = $2B
;Test_UnOp_CPX = $2C
;Test_UnOp_CPY = $2D
;Test_UnOp_CM_Flags = $2E
;Test_UnOp_CPS = $2F

;Test_UnOp_IndirectPointerLo = $30
;Test_UnOp_IndirectPointerHi = $31

TEST_SLO_03:
	LDA #$03
	BNE TEST_SLO
TEST_SLO_07:
	LDA #$07
	BNE TEST_SLO
TEST_SLO_0F:
	LDA #$0F
	BNE TEST_SLO
TEST_SLO_13:
	LDA #$13
	BNE TEST_SLO
TEST_SLO_17:
	LDA #$17
	BNE TEST_SLO
TEST_SLO_1B:
	LDA #$1B
	BNE TEST_SLO
TEST_SLO_1F:
	LDA #$1F
TEST_SLO:
	JSR TEST_UnOp_Setup; Set the opcode
	
	; A lot of these unofficial instruction tests will tell you to "see TEST_SLO" for an explanation. Here it is!
	
	; First of all, the test happens in RAM around address $580.
	; The instruction we are testing for begins at address $593.
	; If your emulator has some debug tools, (Or if it doesn't, your IDE probably does...) consider setting a breakpoint when the program counter is at address $593.
	;	
	; The ASM code in this section might look a little confusing...
	; These JSR instructions lead to subroutines that modify the return address
	; so the .word and .byte parts don't get executed.
	; The format of these tests look like this:	
	;
	; JSR TEST_RunTest_AddrInitAXYF
	; iAddress
	; iValue 
	; iA,   iX,   iY,   iflags
	; rAddress
	; rValue 
	; rA,   rX,   rY,   rflags
	;
	; The address at "iAddress" will be assigned the value of "iValue". 
	; The A register will be assigned the value of iA, the X register will be assigned the value of iX, and so on.
	; Then the test runs, which is pretty much just running the instruction in question. In this case, it's some form of SLO.
	; Then, the value of rAddress is compared with rValue. (If it doesn't match, return error code 1)
	; Then, the value of the A register is compared with rA. (If it doesn't match, return error code 2)
	; Then, the value of the X register is compared with rX. (If it doesn't match, return error code 3)
	; Then, the value of the Y register is compared with rY. (If it doesn't match, return error code 4)
	; Then, the value of the status flags are compared with rflags. (If they don't match, return error code 5)
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500                                     ; Initialize address $500 with...
	.byte $40                                       ; a value of $40.
	.byte $01, $64, $45, (flag_i | flag_c | flag_z) ; A=$01, X=$64, Y=$45, Flags = I|C|Z
	.word $0500                                     ; Then, after the test runs, check address $500...
	.byte $80                                       ; for a value of $80.
	.byte $81, $64, $45, (flag_i | flag_n)          ; Check if A=$81, X=$64, Y=$45, and flags = I|N
	; SLO ;
	; Let's walk through this one for the sake of documentation.
	; $0500 = $40, A = $01
	; SLO will shift the value at $0500 to the left.
	; $40 << 1 = $80, so that's the new value at $0500
	; then, bitwise OR the A register with the result of that previous step.
	; $01 | $80 = $81.
	; So the result is, $0500 = $80, and A = $81.
	; The Negative, Carry, and Zero are the only flags modified, and they behave like ORA in this instance.
	; So in this case, the negative flag is set, carry is cleared, and zero is cleared.	
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $057F                                              ; Initialize address $57F with...
	.byte $FF                                                ; a value of $FF.
	.byte $00, $21, $9E, (flag_i | flag_v)                   ; A=$00, X=$21, Y=$9E, Flags = I|V
	.word $057F                                              ; Then, after the test runs, check address $57F...
	.byte $FE                                                ; for a value of $FE.
	.byte $FE, $21, $9E, (flag_i | flag_n | flag_c | flag_v) ; Check if A=$FE, X=$21, Y=$9E, and flags = I|N|C|V
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $05FF                            ; Initialize address $5FF with...
	.byte $00                              ; a value of $00.
	.byte $00, $FF, $FF, (flag_i | flag_c) ; A=$00, X=$FF, Y=$FF, Flags = I|C
	.word $05FF                            ; Then, after the test runs, check address $5FF...
	.byte $00                              ; for a value of $00.
	.byte $00, $FF, $FF, (flag_i | flag_z) ; Check if A=$00, X=$FF, Y=$FF, and flags = I|Z
	; This one really doesn't have any wild edge cases or anything.
	; it's probably a safe bet to assume if your emulator made it this far, then it's good.	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_RLA_23:
	LDA #$23
	BNE TEST_RLA
TEST_RLA_27:
	LDA #$27
	BNE TEST_RLA
TEST_RLA_2F:
	LDA #$2F
	BNE TEST_RLA
TEST_RLA_33:
	LDA #$33
	BNE TEST_RLA
TEST_RLA_37:
	LDA #$37
	BNE TEST_RLA
TEST_RLA_3B:
	LDA #$3B
	BNE TEST_RLA
TEST_RLA_3F:
	LDA #$3F
TEST_RLA:
	JSR TEST_UnOp_Setup; Set the opcode
	
	; see TEST_SLO for an explanation of the format here.
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $44
	.byte $C1, $64, $45, (flag_i | flag_c | flag_z)
	.word $0500
	.byte $89
	.byte $81, $64, $45, (flag_i | flag_n)
	; RLA ;
	; ROL, then AND ;

	JSR TEST_RunTest_AddrInitAXYF
	.word $0544
	.byte $0F
	.byte $33, $7B, $FE, (flag_i | flag_z | flag_v)
	.word $0544
	.byte $1E
	.byte $12, $7B, $FE, (flag_i | flag_v)

	JSR TEST_RunTest_AddrInitAXYF
	.word $05BF
	.byte $80
	.byte $A5, $E1, $00, (flag_i | flag_z | flag_n)
	.word $05BF
	.byte $00
	.byte $00, $E1, $00, (flag_i | flag_z | flag_c)

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_SRE_43:
	LDA #$43
	BNE TEST_SRE
TEST_SRE_47:
	LDA #$47
	BNE TEST_SRE
TEST_SRE_4F:
	LDA #$4F
	BNE TEST_SRE
TEST_SRE_53:
	LDA #$53
	BNE TEST_SRE
TEST_SRE_57:
	LDA #$57
	BNE TEST_SRE
TEST_SRE_5B:
	LDA #$5B
	BNE TEST_SRE
TEST_SRE_5F:
	LDA #$5F
TEST_SRE:
	JSR TEST_UnOp_Setup; Set the opcode
	
	; see TEST_SLO for an explanation of the format here.
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $F0
	.byte $5A, $64, $45, (flag_i | flag_c | flag_z)
	.word $0500
	.byte $78
	.byte $22, $64, $45, (flag_i)
	; SRE ;
	; LSR, then EOR ;

	JSR TEST_RunTest_AddrInitAXYF
	.word $053A
	.byte $48
	.byte $24, $8C, $8D, (flag_i | flag_v)
	.word $053A
	.byte $24
	.byte $00, $8C, $8D, (flag_i | flag_v | flag_z)
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $05B1
	.byte $01
	.byte $00, $00, $00, (flag_i)
	.word $05B1
	.byte $00
	.byte $00, $00, $00, (flag_i | flag_c | flag_z)

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_RRA_63:
	LDA #$63
	BNE TEST_RRA
TEST_RRA_67:
	LDA #$67
	BNE TEST_RRA
TEST_RRA_6F:
	LDA #$6F
	BNE TEST_RRA
TEST_RRA_73:
	LDA #$73
	BNE TEST_RRA
TEST_RRA_77:
	LDA #$77
	BNE TEST_RRA
TEST_RRA_7B:
	LDA #$7B
	BNE TEST_RRA
TEST_RRA_7F:
	LDA #$7F
TEST_RRA:
	JSR TEST_UnOp_Setup; Set the opcode
	
	; see TEST_SLO for an explanation of the format here.
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $D0
	.byte $07, $64, $45, (flag_i | flag_c | flag_z)
	.word $0500
	.byte $E8
	.byte $EF, $64, $45, (flag_i | flag_n)
	; RRA ;
	; ROR, then ADC ;
	; Notably, the ROR behavior updates the carry flag before the ADC.
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0566
	.byte $11
	.byte $F7, $12, $34, (flag_i | flag_z | flag_v)
	.word $0566
	.byte $08
	.byte $00, $12, $34, (flag_i | flag_z | flag_c)
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $05E1
	.byte $20
	.byte $90, $7B, $F2, (flag_i | flag_z | flag_c)
	.word $05E1
	.byte $90
	.byte $20, $7B, $F2, (flag_i | flag_v | flag_c)
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_SAX_83:
	LDA #$83
	BNE TEST_SAX
TEST_SAX_87:
	LDA #$87
	BNE TEST_SAX
TEST_SAX_8F:
	LDA #$8F
	BNE TEST_SAX
TEST_SAX_97:
	LDA #$97
TEST_SAX:
	JSR TEST_UnOp_Setup; Set the opcode
	
	; see TEST_SLO for an explanation of the format here.
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $5A
	.byte $F3, $3F, $45, (flag_i | flag_c | flag_z | flag_v)
	.word $0500
	.byte $33
	.byte $F3, $3F, $45, (flag_i | flag_c | flag_z | flag_v)
	; SAX ;
	; Store A & X;
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $05D3
	.byte $21
	.byte $5A, $A5, $45, (flag_i)
	.word $05D3
	.byte $00
	.byte $5A, $A5, $45, (flag_i)
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $05EC
	.byte $21
	.byte $90, $E0, $45, (flag_i | flag_c)
	.word $05EC
	.byte $80
	.byte $90, $E0, $45, (flag_i | flag_c)

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_LAX_A3:
	LDA #$A3
	BNE TEST_LAX
TEST_LAX_A7:
	LDA #$A7
	BNE TEST_LAX
TEST_LAX_AF:
	LDA #$AF
	BNE TEST_LAX
TEST_LAX_B3:
	LDA #$B3
	BNE TEST_LAX
TEST_LAX_B7:
	LDA #$B7
	BNE TEST_LAX
TEST_LAX_BF:
	LDA #$BF
TEST_LAX:
	JSR TEST_UnOp_Setup; Set the opcode
	
	; see TEST_SLO for an explanation of the format here.
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $00
	.byte $07, $64, $45, (flag_i | flag_c | flag_v)
	.word $0500
	.byte $00
	.byte $00, $00, $45, (flag_i | flag_c | flag_z | flag_v)
	; LAX ;
	; Load A and X ;

	JSR TEST_RunTest_AddrInitAXYF
	.word $05B3
	.byte $9F
	.byte $00, $00, $88, (flag_i | flag_z)
	.word $05B3
	.byte $9F
	.byte $9F, $9F, $88, (flag_i | flag_n)

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_DCP_C3:
	LDA #$C3
	BNE TEST_DCP
TEST_DCP_C7:
	LDA #$C7
	BNE TEST_DCP
TEST_DCP_CF:
	LDA #$CF
	BNE TEST_DCP
TEST_DCP_D3:
	LDA #$D3
	BNE TEST_DCP
TEST_DCP_D7:
	LDA #$D7
	BNE TEST_DCP
TEST_DCP_DB:
	LDA #$DB
	BNE TEST_DCP
TEST_DCP_DF:
	LDA #$DF
TEST_DCP:
	JSR TEST_UnOp_Setup; Set the opcode
	
	; see TEST_SLO for an explanation of the format here.
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $F5
	.byte $F4, $64, $45, (flag_i)
	.word $0500
	.byte $F4
	.byte $F4, $64, $45, (flag_i | flag_c | flag_z)
	; DCP ;
	; DEC, then  CMP ;
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $05F0
	.byte $00
	.byte $F2, $00, $11, (flag_i)
	.word $05F0
	.byte $FF
	.byte $F2, $00, $11, (flag_i | flag_n)
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0522
	.byte $80
	.byte $80, $8F, $E3, (flag_i)
	.word $0522
	.byte $7F
	.byte $80, $8F, $E3, (flag_i | flag_c)
	

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_ISC_E3:
	LDA #$E3
	BNE TEST_ISC
TEST_ISC_E7:
	LDA #$E7
	BNE TEST_ISC
TEST_ISC_EF:
	LDA #$EF
	BNE TEST_ISC
TEST_ISC_F3:
	LDA #$F3
	BNE TEST_ISC
TEST_ISC_F7:
	LDA #$F7
	BNE TEST_ISC
TEST_ISC_FB:
	LDA #$FB
	BNE TEST_ISC
TEST_ISC_FF:
	LDA #$FF
TEST_ISC:
	JSR TEST_UnOp_Setup; Set the opcode
	
	; see TEST_SLO for an explanation of the format here.
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $3F
	.byte $75, $64, $45, (flag_i)
	.word $0500
	.byte $40
	.byte $34, $64, $45, (flag_i | flag_c)
	; ISC ;
	; INC, then SBC ;
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $05BB
	.byte $96
	.byte $98, $15, $8F, (flag_i)
	.word $05BB
	.byte $97
	.byte $00, $15, $8F, (flag_i | flag_z | flag_c)
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $05BB
	.byte $7F
	.byte $05, $15, $8F, (flag_i)
	.word $05BB
	.byte $80
	.byte $84, $15, $8F, (flag_i | flag_v | flag_n)

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;


TEST_SHA_93:
	; Okay, this one needs an explanation.
	; Per my research, it would appear these instructions behave differently with different manufacturers.
	; The big difference here is the "corruption" of the high byte when the Y register indexes beyond a page boundary.
	; With behavior 1, the high byte of the address bus is bitwise ANDed with A AND X.
	; With behavior 2, the high byte of the address bus is bitwise ANDed with X. (The A register doesn't have any affect on this high byte corruption with behavior 2.)
	; With behavior 3, the high byte of the address bus is bitwise ANDed with (A AND MAGIC)
	; With behavior 4, the high byte of the address bus is bitwise ANDed with (A OR X)

	; Both behaviors can have a "magic number", though it is much more common with behavior 2.
	LDA #PostDMACyclesUntilTestInstruction+3
	STA <Test_UnOp_CycleDelayPostDMA	
	; Since we need to run this instruction to determine the behavior *before* running a series of tests, let's first confirm this instruction's length in bytes.
	; This is SHA (Indirect),Y, which is 2 bytes long.
	LDX #0
	.byte $93, $E8
	CPX #0
	BEQ  TEST_SHA_93_CorrectLength
	LDA #2	; error code 0.
	RTS
;;;;;;;
	
TEST_SHA_93_CorrectLength:
	; Determine if this instruction is using behavior 1, 2, 3, or 4. (or not implemented)
	JSR WriteFFToLowestPageBytes
	LDA #$F0
	STA <Test_UnOp_IndirectPointerLo
	LDA #$1E
	STA <Test_UnOp_IndirectPointerHi
	LDA #$55
	LDX #$AA
	LDY #$10
	.byte $93, Test_UnOp_IndirectPointerLo ; SHA (Test_UnOp_IndirectPointerLo), Y ; (Test_UnOp_IndirectPointerLo) = $1EF0
	; Behavior 1: Hi = ($1E+1) & $55 & $AA = 0	    :: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; Behavior 2: Hi = ($1E+1) & $AA = 0A	        :: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; Behavior 3: Hi = ($1E+1) & ($55 & MAGIC) = ??	:: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; Behavior 4: Hi = ($1E+1) & ($55 | $AA) = 1F   :: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; copy to $50 for debugging.
	JSR CopyLowestPageBytesTo60

	LDA $0A00
	CMP #$FF
	BNE TEST_SHA_Behavior2_93_JMP ; if address $0A00 was updated, this is behavior 2.
	LDA <$00
	CMP #$FF
	BNE TEST_SHA_Behavior1_93_JMP ; if address $0000 was updated, this is behavior 1.
	LDA $1F00
	CMP #$15
	BEQ TEST_SHA_Behavior4_93_JMP
	JMP TEST_SHA_Behavior3_93 ; If neither known behavior occurred, we need to do some annoying extra checks.
;;;;;;;
TEST_SHA_Behavior4_93_JMP
	JMP TEST_SHA_Behavior4_93	
TEST_SHA_Behavior2_93_JMP:
	JMP TEST_SHA_Behavior2_93
TEST_SHA_Behavior1_93_JMP:
	JMP TEST_SHA_Behavior1_93
	
TEST_SHA_9F:
	; See TEST_SHA_93 for an explanation.
	LDA #PostDMACyclesUntilTestInstruction+4
	STA <Test_UnOp_CycleDelayPostDMA
	; Since we need to run this instruction to determine the behavior *before* running a series of tests, let's first confirm this instruction's length in bytes.
	; This is SHA Absolute, which is 3 bytes long.
	LDX #0
	.byte $9F, $E8, $E8
	CPX #0
	BEQ  TEST_SHA_9F_CorrectLength
	LDA #2	; error code 0.
	RTS
;;;;;;;
	
TEST_SHA_9F_CorrectLength:
	
	; Determine if this instruction is using behavior 1, 2, 3, or 4. (or not implemented)
	JSR WriteFFToLowestPageBytes
	LDA #$55
	LDX #$AA
	LDY #$10
	.byte $9F, $F0, $1E	; SHA $1EF0, Y
	; Behavior 1: Hi = ($1E+1) & $55 & $AA = 0	    :: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; Behavior 2: Hi = ($1E+1) & $AA = 0A	        :: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; Behavior 3: Hi = ($1E+1) & ($55 & MAGIC) = ??	:: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; Behavior 4: Hi = ($1E+1) & ($55 | $AA) = 1F   :: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	;		"MAGIC" has been seen to be 00, F5, F9, FA, and FF. Probably other values too.

	
	JSR CopyLowestPageBytesTo60
	LDA $0A00
	CMP #$FF
	BNE TEST_SHA_Behavior2_9F_JMP ; if address $0A00 was updated, this is behavior 2.
	LDA <$00
	CMP #$FF
	BNE TEST_SHA_Behavior1_9F_JMP ; if address $0000 was updated, this is behavior 1.
	LDA $1F00
	CMP #$15
	BEQ TEST_SHA_Behavior4_9F_JMP
	JMP TEST_SHA_Behavior3_9F ; If neither known behavior occurred, we need to do some annoying extra checks.
;;;;;;;
TEST_SHA_Behavior4_9F_JMP
	JMP TEST_SHA_Behavior4_9F
TEST_SHA_Behavior2_9F_JMP:
	JMP TEST_SHA_Behavior2_9F
TEST_SHA_Behavior1_9F_JMP:
	JMP TEST_SHA_Behavior1_9F

TEST_SHA_Behavior1_93:
	LDA #$93
	PHA
	LDA <RunningAllTests
	BNE TEST_SHA_Behavior1_SkipPrints1
	
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22B0
	.byte " SHA Behavior 1", $FF
	JSR PrintTextCentered
	.word $2330
	.byte "SHA magic = $", $FF
	LDA #$F0
	STA <$60
	LDA #$FE
	STA <$61
	LDA #$FF
	LDX #$00
	LDY #$60
	.byte $93, $60 ; SHA ($0060), Y
	LDA <$50
	JSR PrintByte
	
	JSR ResetScrollAndWaitForVBlank
TEST_SHA_Behavior1_SkipPrints1:
	JMP TEST_SHA_Behavior1
TEST_SHA_Behavior1_9F:
	LDA #$9F
	PHA
	LDA <RunningAllTests
	BNE TEST_SHA_Behavior1_SkipPrints
	
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22B0
	.byte " SHA Behavior 1", $FF
	JSR PrintTextCentered
	.word $2330
	.byte "SHA magic = $", $FF
	LDA #$FF
	LDX #$00
	LDY #$60
	.byte $9F, $F0, $FE ; SHA $FEF0, Y
	LDA <$50
	JSR PrintByte
	
	JSR ResetScrollAndWaitForVBlank
TEST_SHA_Behavior1_SkipPrints:
TEST_SHA_Behavior1:

	PLA

	JSR TEST_UnOp_Setup; Set the opcode
	; This test follows the documented behavior of these instructions. Most emulators probably go here.
	; Special thanks to 8BitLord64 for help researching this.
	; Write: A & X & H
	; Hi = Hi & A & X
	JSR TEST_RunTest_AddrInitAXYF
	.word $0525
	.byte $FF
	.byte $FF, $FF, $00, (flag_i)
	.word $0525
	.byte $06
	.byte $FF, $FF, $00, (flag_i)
	; SHA ;
	; This test needs to be VERY carefully made
	; the high byte of the target address can be modified "unexpectedly"
	; let's run some tests where the high byte doesn't change.
	; Store (A & X & H), where "H" is the high byte of the target address + 1.
	JSR TEST_RunTest_AddrInitAXYF
	.word $1D00	; If someone is testing for this instruction, they would surely have RAM mirroring implemented.
	.byte $FF
	.byte $3F, $FF, $00, (flag_i | flag_c | flag_z | flag_v)
	.word $0500
	.byte $1E
	.byte $3F, $FF, $00, (flag_i | flag_c | flag_z | flag_v)
	
	; Now to make the high byte go unstable.
	JSR TEST_RunTest_AddrInitAXYF
	.word $1F10 ; $1E90 will be the operand.
	.byte $FF
	.byte $0D, $FF, $80, (flag_i | flag_c | flag_z | flag_v)
	.word $0510
	.byte $0D
	.byte $0D, $FF, $80, (flag_i | flag_c | flag_z | flag_v)
	; Hi = ($1E+1) & A & X;
	; 	 = $0D (A mirror of $05xx)
	; $510 = A & X & H
	;	   = $0D & $FF & $1F
	;	   = 0D
	INC <$55 ; make this non-zero for the test.	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0555 ; $0402 will be the operand.
	.byte $FF
	.byte $F0, $FF, $FF, (flag_i)
	.word $0055
	.byte $00
	.byte $F0, $FF, $FF, (flag_i)
	; Hi = ($1E+1) & A & X;
	; 	 = $00
	; $510 = A & X & H
	;	   = $F0 & $FF & $05
	;	   = 00
	
	; And now to test if the value written is still ANDed with H if the cycle before the write had a DMA.
	PHA
	LDA #$20
	STA $0580
	LDA #Low(DMASync_50MinusACyclesRemaining)
	STA $0581
	LDA #High(DMASync_50MinusACyclesRemaining)
	STA $0582	
	LDA #$7
	STA <initialSubTest	; The following test will give error codes, 7, 8, 9, A, B, and C. Error code 7 is probably the only one that will show up.
	PLA
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $5A
	.byte $8F, $FF, $00, (flag_i)
	.word $0500
	.byte $8F	; H isn't part of the equation anymore.
	.byte $8F, $FF, $00, (flag_i)
	
;; END OF TEST ;;
	LDA #5	; Pass, "code 1"
	RTS
;;;;;;;
	
TEST_SHA_Behavior2_93:
	LDA #$93
	PHA	
	LDA <RunningAllTests
	BNE TEST_SHA_Behavior2_SkipPrints1
	
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22B0
	.byte " SHA Behavior 2", $FF
	JSR PrintTextCentered
	.word $2330
	.byte "SHA magic = $", $FF
	LDA #$F0
	STA <$60
	LDA #$FE
	STA <$61
	LDA #$FF
	LDX #$00
	LDY #$60
	.byte $93, $60; SHA ($0060), Y
	LDA <$50
	JSR PrintByte
	
	JSR ResetScrollAndWaitForVBlank
TEST_SHA_Behavior2_SkipPrints1:
	JMP TEST_SHA_Behavior2
TEST_SHA_Behavior2_9F:
	LDA #$9F
	PHA	
	LDA <RunningAllTests
	BNE TEST_SHA_Behavior2_SkipPrints
	
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22B0
	.byte " SHA Behavior 2", $FF
	JSR PrintTextCentered
	.word $2330
	.byte "SHA magic = $", $FF
	LDA #$FF
	LDX #$00
	LDY #$60
	.byte $9F, $F0, $FE ; SHA $FEF0, Y
	LDA <$50
	JSR PrintByte
	
	JSR ResetScrollAndWaitForVBlank
TEST_SHA_Behavior2_SkipPrints:
TEST_SHA_Behavior2:
	PLA
	JSR TEST_UnOp_Setup; Set the opcode
	; This test follows the behavior of many consoles I tested, though differs from the documentation.
	; Special thanks to GTAce, Fiskbit, and Lain for helping research this.
	; Write: A & (X | Magic) & H
	; Hi = Hi & X
	
	; We can not make any assumptions on what "magic" is. Therefore, X needs to always be FF, or at least contain the same bits as A.
	JSR TEST_RunTest_AddrInitAXYF
	.word $0525
	.byte $FF
	.byte $FF, $FF, $10, (flag_i)
	.word $0525
	.byte $06
	.byte $FF, $FF, $10, (flag_i)
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $1D00
	.byte $FF
	.byte $03, $13, $00, (flag_i)
	.word $0500
	.byte $02
	.byte $03, $13, $00, (flag_i)
	
	; Now to make the high byte go unstable.
	; We need to make sure X equals A here, since we don't know what MAGIC will be.
	JSR TEST_RunTest_AddrInitAXYF
	.word $1F10 ; $1E90 will be the operand.
	.byte $FF
	.byte $0A, $0A, $80, (flag_i | flag_c | flag_z | flag_v)
	.word $0A10
	.byte $0A
	.byte $0A, $0A, $80, (flag_i | flag_c | flag_z | flag_v)
	; the high byte will only be ANDed with X (FF in this case)
	
	; And now to test if the value written is still ANDed with H if the cycle before the write had a DMA.
	PHA
	LDA #$20
	STA $0580
	LDA #Low(DMASync_50MinusACyclesRemaining)
	STA $0581
	LDA #High(DMASync_50MinusACyclesRemaining)
	STA $0582	
	LDA #$7
	STA <initialSubTest	; The following test will give error codes, 7, 8, 9, A, B, and C. Error code 7 is probably the only one that will show up.
	PLA
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $5A
	.byte $8F, $FF, $00, (flag_i)
	.word $0500
	.byte $8F	; H isn't part of the equation anymore.
	.byte $8F, $FF, $00, (flag_i)
	
	;; END OF TEST ;;
	LDA #9	; Pass, "code 2"
	RTS
;;;;;;;

TEST_SHS_9B:
	; See TEST_SHA_93 for more information.
	LDA #PostDMACyclesUntilTestInstruction+4
	STA <Test_UnOp_CycleDelayPostDMA
	; Determine if this instruction is using behavior 1, 2, 3, or 4. (or not implemented)
	; Since we need to run this instruction to determine the behavior *before* running a series of tests, let's first confirm this instruction's length in bytes.
	; This is SHS Absolute, which is 3 bytes long.
	TSX
	STX <Copy_SP
	LDX #0
	.byte $9B, $E8, $E8
	CPX #0
	BEQ  TEST_SHS_9B_CorrectLength
	LDX <Copy_SP
	TXS
	LDA #2	; error code 0.
	RTS
;;;;;;;
	
TEST_SHS_9B_CorrectLength:
	; Whichever choice of behavior your emulator used for SHA, (behavior 1 vs behavior 2) you should use the same choice of behavior for the SHS instruction. (behavior 1 or behavior 2)
	LDX <Copy_SP
	TXS
	JSR WriteFFToLowestPageBytes
	TSX
	STX <Copy_SP
	LDA #$55
	LDX #$AA
	LDY #$10
	.byte $9B, $F0, $1E	; SHS $1EF0, Y
	; Behavior 1: Hi = ($1E+1) & $55 & $AA = 0	    :: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; Behavior 2: Hi = ($1E+1) & $AA = 0A	        :: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; Behavior 3: Hi = ($1E+1) & ($55 & MAGIC) = ??	:: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	; Behavior 4: Hi = ($1E+1) & ($55 | $AA) = 1F   :: write ($1E+1) & $55 & ($AA | MAGIC) = ?? & $1F (we don't know what MAGIC is, but the result must be $1F or less)
	JSR CopyLowestPageBytesTo60
	LDX <Copy_SP
	TXS
	LDA $A00
	CMP #$FF
	BNE TEST_SHS_Behavior2_9B_JMP ; if address $0A00 was updated, this is behavior 2.
	LDA <$00
	CMP #$FF
	BNE TEST_SHS_Behavior1_9B ; if address $0000 was updated, this is behavior 1.
	LDA $1F00
	CMP #$15
	BEQ TEST_SHS_Behavior4_9B_JMP
	JMP TEST_SHS_Behavior3_9B ; If neither known behavior occurred, we need to do some annoying extra checks.
;;;;;;;

TEST_SHS_Behavior4_9B_JMP:
	JMP TEST_SHS_Behavior4_9B
	
TEST_SHS_Behavior2_9B_JMP:
	JMP TEST_SHS_Behavior2_9B
	
TEST_SHS_Behavior1_9B:
	LDA <RunningAllTests
	BNE TEST_SHS_Behavior1_SkipPrints
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22D0
	.byte " SHS Behavior 1", $FF
	JSR PrintTextCentered
	.word $2350
	.byte "SHS magic = $", $FF
	TSX
	STX <Copy_SP
	LDA #$FF
	LDX #$00
	LDY #$60
	.byte $9B, $F0, $FE ; SHS $FEF0, Y
	LDX <Copy_SP
	TXS
	LDA <$50
	JSR PrintByte
	JSR ResetScrollAndWaitForVBlank
TEST_SHS_Behavior1_SkipPrints:
	LDA #$9B
	JSR TEST_UnOp_Setup; Set the opcode
	; This test follows the documented behavior of these instructions. Most emulators probably go here.
	; Special thanks to 8BitLord64 for help researching this.
	; Write: A & X & H
	; Hi = Hi & A & X
	JSR TEST_RunTest_AddrInitAXYFS
	.word $0525
	.byte $FF
	.byte $FF, $FF, $00, (flag_i), $FF
	.word $0525
	.byte $06
	.byte $FF, $FF, $00, (flag_i), $FF
	; SHS ;
	; This test needs to be VERY carefully made
	; This test also modifies the stack pointer.
	; the high byte of the target address can be modified "unexpectedly"
	; let's run some tests where the high byte doesn't change.
	; Store (A & X & H), where "H" is the high byte of the target address + 1.
	JSR TEST_RunTest_AddrInitAXYFS
	.word $1D00	; If someone is testing for this instruction, they would surely have RAM mirroring implemented.
	.byte $FF
	.byte $3F, $F5, $00, (flag_i | flag_c | flag_z | flag_v), $56
	.word $0500
	.byte $14
	.byte $3F, $F5, $00, (flag_i | flag_c | flag_z | flag_v), $35
	
	; Now to make the high byte go unstable.
	JSR TEST_RunTest_AddrInitAXYFS
	.word $1F10 ; $1E90 will be the operand.
	.byte $FF
	.byte $0D, $15, $80, (flag_i | flag_c | flag_z | flag_v), $FF
	.word $0510
	.byte $05
	.byte $0D, $15, $80, (flag_i | flag_c | flag_z | flag_v), $05
	; Hi = ($1E+1) & A & X;
	; 	 = $05
	; $510 = A & X & H
	;	   = $0D & $15 & $1F
	;	   = 5
	INC <$55 ; make this non-zero for the test.	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $0555 ; $0402 will be the operand.
	.byte $FF
	.byte $F0, $09, $FF, (flag_i), $77
	.word $0055
	.byte $00
	.byte $F0, $09, $FF, (flag_i), $00
	; Hi = ($1E+1) & A & X;
	; 	 = $00
	; $510 = A & X & H
	;	   = $0D & $15 & $1F
	;	   = 5
	
	PHA
	LDA #$20
	STA $0580
	LDA #Low(DMASync_50MinusACyclesRemaining)
	STA $0581
	LDA #High(DMASync_50MinusACyclesRemaining)
	STA $0582	
	LDA #$7
	STA <initialSubTest	; The following test will give error codes, 7, 8, 9, A, B, and C. Error code 7 is probably the only one that will show up.
	PLA
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $0500
	.byte $5A
	.byte $8F, $FF, $00, (flag_i), $9F
	.word $0500
	.byte $8F
	.byte $8F, $FF, $00, (flag_i), $8F
	
;; END OF TEST ;;
	LDA #5	; Pass "code 1"
	RTS
;;;;;;;

TEST_SHS_Behavior2_9B:
	LDA <RunningAllTests
	BNE TEST_SHS_Behavior2_SkipPrints
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22D0
	.byte " SHS Behavior 2", $FF
	JSR PrintTextCentered
	.word $2350
	.byte "SHS magic = $", $FF
	TSX
	STX <Copy_SP
	LDA #$FF
	LDX #$00
	LDY #$60
	.byte $9B, $F0, $FE ; SHS $FEF0, Y
	LDX <Copy_SP
	TXS
	LDA <$50
	JSR PrintByte
	JSR ResetScrollAndWaitForVBlank
TEST_SHS_Behavior2_SkipPrints:
	LDA #$9B
	JSR TEST_UnOp_Setup; Set the opcode
	JSR TEST_RunTest_AddrInitAXYFS
	.word $0525
	.byte $FF
	.byte $FF, $FF, $10, (flag_i), $FF
	.word $0525
	.byte $06
	.byte $FF, $FF, $10, (flag_i), $FF
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $1D00
	.byte $FF
	.byte $03, $FF, $00, (flag_i), $FF
	.word $0500
	.byte $02
	.byte $03, $FF, $00, (flag_i), $03
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $1F10 ; $1E90 will be the operand.
	.byte $FF
	.byte $0A, $0A, $80, (flag_i | flag_c | flag_z | flag_v), $7E
	.word $0A10
	.byte $0A
	.byte $0A, $0A, $80, (flag_i | flag_c | flag_z | flag_v), $0A

	PHA
	LDA #$20
	STA $0580
	LDA #Low(DMASync_50MinusACyclesRemaining)
	STA $0581
	LDA #High(DMASync_50MinusACyclesRemaining)
	STA $0582	
	LDA #$7
	STA <initialSubTest	; The following test will give error codes, 7, 8, 9, A, B, and C. Error code 7 is probably the only one that will show up.
	PLA
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $0500
	.byte $5A
	.byte $8F, $FF, $00, (flag_i), $9F
	.word $0500
	.byte $8F
	.byte $8F, $FF, $00, (flag_i), $8F

;; END OF TEST ;;
	LDA #9	; Pass "code 2"
	RTS
;;;;;;;

TEST_SHY_9C:
	LDA #PostDMACyclesUntilTestInstruction+4
	STA <Test_UnOp_CycleDelayPostDMA
	LDA #$9C
	JSR TEST_UnOp_Setup; Set the opcode
	JSR TEST_RunTest_AddrInitAXYF
	.word $15BB
	.byte $7F
	.byte $11, $00, $FF, (flag_i)
	.word $15BB
	.byte $16
	.byte $11, $00, $FF, (flag_i)
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $1D00
	.byte $7F
	.byte $33, $00, $0F, (flag_i)
	.word $1D00
	.byte $0E
	.byte $33, $00, $0F, (flag_i)

	; Goes unstable.
	JSR TEST_RunTest_AddrInitAXYF
	.word $1F10
	.byte $7F
	.byte $77, $80, $05, (flag_i)
	.word $510
	.byte $05
	.byte $77, $80, $05, (flag_i)

	; And now to test if the value written is still ANDed with H if the cycle before the write had a DMA.
	PHA
	LDA #$20
	STA $0580
	LDA #Low(DMASync_50MinusACyclesRemaining)
	STA $0581
	LDA #High(DMASync_50MinusACyclesRemaining)
	STA $0582	
	LDA #$7
	STA <initialSubTest	; The following test will give error codes, 7, 8, 9, A, B, and C. Error code 7 is probably the only one that will show up.
	PLA
	
	; SHY just becomes STY if a DMA occurs on the right cpu cycle.
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $5A
	.byte $80, $00, $A5, (flag_i)
	.word $0500
	.byte $A5	; H isn't part of the equation anymore.
	.byte $80, $00, $A5, (flag_i)

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_SHX_9E:
	LDA #PostDMACyclesUntilTestInstruction+4
	STA <Test_UnOp_CycleDelayPostDMA
	LDA #$9E
	JSR TEST_UnOp_Setup; Set the opcode
	JSR TEST_RunTest_AddrInitAXYF
	.word $15BB
	.byte $7F
	.byte $11, $FF, $00, (flag_i)
	.word $15BB
	.byte $16
	.byte $11, $FF, $00, (flag_i)
	
	JSR TEST_RunTest_AddrInitAXYF
	.word $1D00
	.byte $7F
	.byte $33, $0F, $00, (flag_i)
	.word $1D00
	.byte $0E
	.byte $33, $0F, $00, (flag_i)

	; Goes unstable.
	JSR TEST_RunTest_AddrInitAXYF
	.word $1F10
	.byte $7F
	.byte $77, $05, $80, (flag_i)
	.word $510
	.byte $05
	.byte $77, $05, $80, (flag_i)

	; And now to test if the value written is still ANDed with H if the cycle before the write had a DMA.
	PHA
	LDA #$20
	STA $0580
	LDA #Low(DMASync_50MinusACyclesRemaining)
	STA $0581
	LDA #High(DMASync_50MinusACyclesRemaining)
	STA $0582	
	LDA #$7
	STA <initialSubTest	; The following test will give error codes, 7, 8, 9, A, B, and C. Error code 7 is probably the only one that will show up.
	PLA
	
	; SHX just becomes STX if a DMA occurs on the right cpu cycle.
	JSR TEST_RunTest_AddrInitAXYF
	.word $0500
	.byte $5A
	.byte $80, $A5, $00, (flag_i)
	.word $0500
	.byte $A5	; H isn't part of the equation anymore.
	.byte $80, $A5, $00, (flag_i)
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_LAE_BB:
	LDA #$BB
	JSR TEST_UnOp_Setup; Set the opcode
	JSR TEST_RunTest_AddrInitAXYFS
	.word $500
	.byte $5A
	.byte $11, $FF, $00, (flag_i | flag_v), $CA
	.word $500
	.byte $5A
	.byte $4A, $4A, $00, (flag_i | flag_v), $4A

	JSR TEST_RunTest_AddrInitAXYFS
	.word $5E3
	.byte $C3
	.byte $7C, $99, $52, (flag_i), $9A
	.word $5E3
	.byte $C3
	.byte $82, $82, $52, (flag_i | flag_n), $82
	
	JSR TEST_RunTest_AddrInitAXYFS
	.word $5E3
	.byte $04
	.byte $AB, $CD, $EF, (flag_i | flag_c | flag_n), $90
	.word $5E3
	.byte $04
	.byte $00, $00, $EF, (flag_i | flag_c | flag_z), $00 ;
	; NOTE: Yes, the stack pointer will be set to 00;
	;       Yes, the test will then PHA and PHP.
	;       No, this will not corrupt the bottom of the stack, for the stack pointer is initialized to $EF during the reset routine I wrote.
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_ANC_0B:
	LDA #$0B
	BNE TEST_ANC
TEST_ANC_2B:
	LDA #$2B
TEST_ANC:
	; see TEST_SLO for an explanation of how these tests work.
	; Except this one is slightly different, so let me explain.
	; TEST_RunTest_ImmOperandAXYF is similar to TEST_RunTest_AddrInitAXYF,
	; but instead of iAddress, iValue, iA, iX, iY, iFlags, rAddress, rValue, rA, rX, rY, rFlags
	; this function uses operand, iA, iX, iY, iFlags, rA, rX, rY, rFlags.
	; Error code 2 means A didn't match the expected result.
	; Error code 3 means X didn't match the expected result.
	; Error code 4 means Y didn't match the expected result.
	; Error code 5 means the flags didn't match the expected result.
	JSR TEST_UnOp_Setup ; Set the opcode
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $F0
	.byte $5A, $64, $45, (flag_i | flag_z | flag_c)
	.byte $50, $64, $45, (flag_i)
	; ANC ;
	; Bitwise AND with Accumulator then Set Carry if Negative
	; $5A & $F0 = 50	
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $F5
	.byte $81, $00, $01, (flag_i | flag_v)
	.byte $81, $00, $01, (flag_i | flag_c | flag_n | flag_v)
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $5A
	.byte $A5, $FF, $5A, (flag_i | flag_c)
	.byte $00, $FF, $5A, (flag_i | flag_z)	
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;	
	
TEST_ASR_4B:
	LDA #$4B
	JSR TEST_UnOp_Setup ; Set the opcode
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $F0
	.byte $81, $64, $45, (flag_i | flag_z | flag_c)
	.byte $40, $64, $45, (flag_i)
	; ASR ;
	; Bitwise AND with Accumulator then Logical Shift Right Accumulator
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $52
	.byte $43, $00, $01, (flag_i | flag_c | flag_v)
	.byte $21, $00, $01, (flag_i | flag_v)
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $41
	.byte $BF, $55, $AA, (flag_i | flag_z | flag_c)
	.byte $00, $55, $AA, (flag_i | flag_z | flag_c)	
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_ARR_6B:
	LDA #$6B
	JSR TEST_UnOp_Setup ; Set the opcode
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $F2
	.byte $EE, $64, $45, (flag_i | flag_z | flag_v)
	.byte $71, $64, $45, (flag_i | flag_c)
	; ARR ;
	; Bitwise AND with A then Rotate A Right and check bits
	; Negative flag = bit 7
	; Carry flag = bit 6
	; Overflow flag = bit 5 XOR bit 6
	; Zero flag = result is zero
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $01
	.byte $59, $64, $45, (flag_i | flag_z)
	.byte $00, $64, $45, (flag_i | flag_z)
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $4F
	.byte $F3, $64, $45, (flag_i | flag_z | flag_c)
	.byte $A1, $64, $45, (flag_i | flag_v | flag_n)
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_ANE_8B:
	LDA #$8B
	JSR TEST_UnOp_Setup ; Set the opcode
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $00
	.byte $5A, $3B, $45, (flag_i | flag_z | flag_c)
	.byte $00, $3B, $45, (flag_i | flag_z | flag_c)
	; ANE ;
	; A = (((A | Magic) & X) & Immediate)
	; The "Magic" value is not consistent, and so this test cannot rely on any specific value.
	; It is possible to test and see what this value is, but it could be different between instances of running the test.
	; Because of this, the tests used here need to specifically verify behavior only in cases where the magic value does not alter the outcome.
	; Basically, unless Immediate is $00, or A is $FF, the outcome is not guaranteed.
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $CF
	.byte $FF, $9F, $99, (flag_i | flag_z | flag_v)
	.byte $8F, $9F, $99, (flag_i | flag_n | flag_v)
	
	; That's pretty much all we can test with this instruction, so we're good to go!
	; Let's also determine the magic number, and draw that on screen.
	LDA RunningAllTests
	BNE ANE_SkipPrintMagic
	JSR WaitForVBlank
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $2330
	.byte "ANE magic = $", $FF
	LDA #0
	LDX #$FF
	.byte $8B, $FF ; ANE #$FF
	JSR PrintByte
	JSR ResetScroll
ANE_SkipPrintMagic:
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_LXA_AB:
	LDA #$AB
	JSR TEST_UnOp_Setup ; Set the opcode
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $00
	.byte $5A, $3B, $45, (flag_i | flag_z | flag_c)
	.byte $00, $00, $45, (flag_i | flag_z | flag_c)
	; LXA ;
	; A = ((A | Magic) & Immediate), X = A
	; The "Magic" value is not consistent, and so this test cannot rely on any specific value.
	; It is possible to test and see what this value is, but it could be different between tests.
	; Because of this, the tests used here need to specifically verify behavior only in cases where the magic value does not alter the outcome.
	; Basically, unless Immediate is $00, or A is $FF, the outcome is not guaranteed.
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $A5
	.byte $FF, $8F, $99, (flag_i | flag_z | flag_v)
	.byte $A5, $A5, $99, (flag_i | flag_n | flag_v)
	
	; That's pretty much all we can test with this instruction, so we're good to go!
	; Let's also determine the magic number, and draw that on screen.
	LDA RunningAllTests
	BNE LXA_SkipPrintMagic
	JSR WaitForVBlank
	JSR PrintTextCentered
	.word $2350
	.byte "LXA magic = $", $FF
	LDA #0
	.byte $AB, $FF ; LXA #$FF
	JSR PrintByte
	JSR ResetScroll
LXA_SkipPrintMagic:
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;
	
TEST_AXS_CB:
	LDA #$CB
	JSR TEST_UnOp_Setup ; Set the opcode
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $10
	.byte $F0, $B0, $45, (flag_i | flag_z | flag_c)
	.byte $F0, $A0, $45, (flag_i | flag_c | flag_n)
	; AXS ;
	; X = (A&X) - Immediate
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $00
	.byte $5A, $CC, $FF, (flag_i | flag_z | flag_c)
	.byte $5A, $48, $FF, (flag_i | flag_c)
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $E5
	.byte $00, $66, $45, (flag_i | flag_z | flag_c | flag_v)
	.byte $00, $1B, $45, (flag_i | flag_v)
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $45
	.byte $C5, $5F, $00, (flag_i | flag_n)
	.byte $C5, $00, $00, (flag_i | flag_z | flag_c)
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $40
	.byte $10, $50, $00, (flag_i | flag_n)
	.byte $10, $D0, $00, (flag_i | flag_n)
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_SBC_EB:
	LDA #$EB
	JSR TEST_UnOp_Setup ; Set the opcode
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $10
	.byte $F0, $22, $75, (flag_i | flag_z | flag_c | flag_v)
	.byte $E0, $22, $75, (flag_i | flag_c | flag_n)
	; SBC ;
	; It's the same as the official SBC Immediate instruction.
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $EE
	.byte $52, $93, $B2, (flag_i)
	.byte $63, $93, $B2, (flag_i)
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $80
	.byte $05, $C0, $1F, (flag_i | flag_z | flag_c | flag_v | flag_n)
	.byte $85, $C0, $1F, (flag_i| flag_v | flag_n)
	
	JSR TEST_RunTest_ImmOperandAXYF
	.byte $43
	.byte $44, $C0, $1F, (flag_i)
	.byte $00, $C0, $1F, (flag_i| flag_z | flag_c)
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_DMA_Plus_OpenBus:
	;;; Test 1 [DMA + Open Bus]: Check if reading from $4000 returns $40, and not zero. ;;;
	LDA $4000
	CMP #$40
	BNE FAIL_DMA_Plus_OpenBus
	INC <ErrorCode

	;;; Test 2 [DMA + Open Bus]: If the DMA occurs just before the Open Bus read, it will update the data bus to $00 ;;;
	JSR DMASync_50CyclesRemaining	; sync DMA
	JSR Clockslide_47
	LDA $4000 ; <------- [Opcode] [Operand1] [Operand2] [*DMA*] [Read]
	BNE FAIL_DMA_Plus_OpenBus
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_DMA_Plus_OpenBus:
	JMP TEST_Fail

TEST_DMA_Plus_2007_Prep:
	JSR DisableRendering ; let's disable rendering for this one.
	LDX #$2C
	STX $2006
	LDX #0
	STX $2006
	STX $2007 ; write 0 to VRAM $2800
	INX
	STX $2007 ; write 1 to VRAM $2801
	INX
	STX $2007 ; write 2 to VRAM $2802
	INX
	STX $2007 ; write 3 to VRAM $2803
	INX
	STX $2007 ; write 4 to VRAM $2804
	LDX #$2C
	STX $2006
	LDX #$01
	STX $2006 ; and set 'v' back to $2C00
	LDA $2007 ; read $2007 and prep the buffer.
	RTS
;;;;;;;

TEST_DMA_Plus_2007R:
	; Here's the set up:
	; VRAM will read 0 1 2 3 4
	; The LDA $2007 instruction has 4 read cycles.
	; [Opcode] [Operand1] [Operand2] [Read $2007]
	; if the DMA occurs between [Operand2] and [Read $2007], the ppu 'v' register will be incremented twice due to the DMA's dummy cycles.
	JSR TEST_DMA_Plus_2007_Prep	
	JSR DMASync_50CyclesRemaining	; sync DMA
	; We have 50 CPU cycles until the DMA occurs.
	JSR Clockslide_47
	LDA $2007 ; <------- [Opcode] [Operand1] [Operand2] [*DMA*] [Read]
	NOP 
	NOP	
	
	;;; Test 1 [DMA + $2007 Read]: verify PPU buffer behavior ;;;
	BEQ TEST_Fail7 ; if the value of A is $00, then your PPU buffer is probably not implemented correctly.
	INC <ErrorCode
	
	;;; Test 2 [DMA + $2007 Read]: Check DMA timing ;;;
	CMP #$01
	BEQ TEST_Fail7 ; if the value of A is $01, then the timing of the DMA is off.
	INC <ErrorCode
	
	;;; Test 3 [DMA + $2007 Read]: Check the DMA dummy reads occurred the correct number of times ;;;	
	CMP #$03
	BMI TEST_Fail7
	INC <ErrorCode
	;; END OF TEST ;;
	
	JSR ResetScrollAndWaitForVBlank
	JSR EnableRendering_BG	
	LDA #1
	RTS
;;;;;;;

TEST_DMA_Plus_2007W:
	; Here's the set up:
	; VRAM will read 0 1 2 3 4
	; The STA $2007 instruction has 3 read cycles, then a write cycle.
	; [Opcode] [Operand1] [Operand2] [Write $2007]
	; However, DMC DMA's cannot interrupt a write cycle! Therefore, the address bus cannot be $2007 during the DMA, so nothing unusual happens!	
	; This test only has relevant results if the DMA + $2007R rest passes.
	;;; Test 1 [DMA + $2007 Write]: The DMA + $2006 Read test passes. ;;;
	JSR TEST_DMA_Plus_2007R
	LDX #1
	STX <ErrorCode
	CMP #1
	BNE TEST_Fail7
	INC <ErrorCode

	JSR TEST_DMA_Plus_2007_Prep	; the v register is now at 2C01
	JSR DMASync_50CyclesRemaining	; sync DMA
	; We have 50 CPU cycles until the DMA occurs.
	JSR Clockslide_45 ;+45 cycles
	LDA #$5A		  ;+2 cycles
	STA $2007 ; <------- [Opcode] [Operand1] [Operand2] [DMA attempts, but fails. Write] [Opcode (NOP)] [*DMA*]
	NOP 	  ; The DMA occurs inside this NOP, if your emulator is timing it right.
	NOP		  ; And the v register is now at $2C02. It was not incremented extra times in the DMA, so LDA $2007 read the expected value.
	;;; Test 2 [DMA + $2007 Write]: The v register should be at $2C02 ;;;
	JSR DoubleLDA2007
	CMP #$03
	BNE TEST_Fail7
	;; END OF TEST ;;
	
	JSR ResetScrollAndWaitForVBlank
	JSR EnableRendering_BG	
	LDA #1
	RTS
;;;;;;;

TEST_Fail7:
	JSR ResetScrollAndWaitForVBlank
TEST_Fail8:
	JSR EnableRendering_BG	
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

Test_ProgramCounter_Wraparound:
	LDX #0
Test_ProgramCounter_WraparoundLoop1:
	LDA TEST_OpenBus_IRQRoutine,X ; Re-use this BRK routine.
	STA $600, X
	INX
	CPX #8
	BNE Test_ProgramCounter_WraparoundLoop1

	;;; Test 1 [Program Counter Wraparound]: Executing from $FFFF should wrap around to address $0000 ;;;
	LDA #$00
	STA <$00
	LDA #$60
	STA <$01
	JSR $FFFF ; .byte $06, $00 = ASL <$00; $01 = 60, RTS
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_VBlank_Beginning:
	;;; Test 1 [VBLank Beginning]: Tests the timing of the $2002 VBlank flag ;;;
	; Special thanks to blargg for figuring this stuff out.
	JSR DisableRendering
	LDX #0
TEST_VBlank_Beginning_Loop:
	TXA
	PHA	
	JSR VblSync_Plus_A
	; This next CPU cycle is synced with PPU cycle 1+A for this frame.
	; Let's "subtract" 5 CPU cycles.
	JSR ClockslideFromWord
	.word 29776
	LDX $2002
	LDY $2002
	; Here's how this test works.
	; When A=0, the LDX instruction is too early, and the LDY instruction happens after VBlank begins.
	;	- In that case, X=$00, but Y=$80 (The bits get rearranged, and this is stored at $50 as "02")
	; Every iteration of this loop, this test will run 1 PPU cycle closer to VBlank than the previous iteration.
	; When A=4, the LDX instruction will read $2002 on the same cycle that would otherwise set the VBlank flag.
	;	- in that case, the value read is $00, and the VBlank flag is NOT set afterwards.	X=$00, Y=$00
	; When A>=5, the read cycle of the LDX instruction will be after VBlank begins. X=$80, (the VBlank flag is cleared, so...) Y=$00.
	;	-(The bits get rearranged, and this is stored at $50 as "01")
	
	; Put the X register into bit 1, and the Y register into bit 2.
	TXA
	ASL A
	LDA #0
	ROL A
	STA <$00
	TYA
	ASL A
	LDA #0
	ROL A
	ASL A
	ORA <$00
	; A should now be 0000 00XY, where X and Y are bit 7 of X and Y.
	STA <$00
	PLA
	TAX
	LDA <$00
	STA <$50,X
	INX
	CPX #$07
	BNE TEST_VBlank_Beginning_Loop
	; Address $50 should now look exactly like TEST_VBlank_Beginning_Expected_Results
	LDX #0
TEST_VBlank_Beginning_Loop2:
	LDA <$50,X
	CMP TEST_VBlank_Beginning_Expected_Results,X
	BNE TEST_Fail9
	INX
	CPX #$03 ; since byte 2 in this list could depend on CPU/PPU clock alignment...
	BNE TEST_VBlank_Beginning_Loop2_SkipByte2	; let's ignore it.
	INX	
TEST_VBlank_Beginning_Loop2_SkipByte2:
	CPX #$07
	BNE TEST_VBlank_Beginning_Loop2
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;
	
TEST_Fail9:
	JSR EnableRendering_BG	
	JMP TEST_Fail

TEST_VBlank_Beginning_Expected_Results:
	;				     $00 is also acceptable in the fourth byte (byte 3), depending on CPU/PPU clock alignment.
	.byte $02, $02, $02, $02, $00, $01, $01
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_VBlank_End:
	;;; Test 1 [VBLank End]: Tests the timing of the $2002 VBlank flag ;;;
	; Special thanks to blargg for figuring this stuff out.
	JSR DisableRendering
	LDX #0
TEST_VBlank_End_Loop:
	TXA
	JSR VblSync_Plus_A
	; This next CPU cycle is synced with PPU cycle 1+A for this frame.
	; VBlank ends in about 2273.333 CPU cycles.
	; So let's stall for 2273-4 cycles, as this upcoming LDA takes 4 cycles.
	JSR ClockslideFromWord
	.word 2269
	LDA $2002
	; Here's how this test works.
	; When A=0, the LDA instruction occurs before VBlank ends.
	; Every iteration of this loop, this test will run 1 PPU cycle closer to the end of VBlank than the previous iteration.
	; Eventually, the VBlank flag is no longer set when the LDA instruction reads from $2002. (when A>=4)
	; The bits are rearranged so the VBlank flag gets stored in bit 0, and this value is written to $50,X
	ASL A	; Shift VBlank flag into carry
	LDA #0	; clear A
	ROL A	; Rotate carry into bit 0.
	STA <$50,X	; store in $50,X
	INX	
	CPX #$07
	BNE TEST_VBlank_End_Loop ; loop until X=7
	; Address $50 should now look exactly like TEST_VBlank_Beginning_Expected_Results
	LDX #0
TEST_VBlank_End_Loop2:
	LDA <$50,X
	CMP TEST_VBlank_End_Expected_Results,X
	BNE TEST_Fail9
	INX
	CPX #$07
	BNE TEST_VBlank_End_Loop2
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_VBlank_End_Expected_Results:
	.byte $01, $01, $01, $01, $00, $00, $00
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

FAIL_NMI_Control1:
	JSR DisableNMI
	JMP TEST_Fail

TEST_NMI_Control:
	; Special thanks to blargg. I'm pretty much just doing what they did here.
	LDA #$E8	; INX opcode
	STA $700
	LDA #$40	; RTI opcode
	STA $701
	;;; Test 1 [NMI Control]: The NMI should not occur when disabled. ;;;
	; The NMI *should* already be disabled (and it being enabled during the "WaitForVBlank" that happened before the jump here would be problematic...)
	; but let's test this anyway.
	LDX #0
	JSR Clockslide_29780 ; Wait 1 frame.
	CPX #0
	BNE FAIL_NMI_Control1 ; If the NMI occurs, it will run INX, ... RTI. That would increment X to 1, thus failing the test.
	INC <ErrorCode
	
	;;; Test 2 [NMI Control]: The NMI should occur at VBlank when enabled. ;;;
	; Again, reaching this test would be impossible without the NMI occurring, so I have a hunch it won't fail this one.
	JSR ClockslideFromWord
	.word 2269 ; wait long enough that VBlank should be over.
	JSR EnableNMI
	; X is still zero.
	JSR Clockslide_29780 ; Wait 1 frame.
	CPX #1
	BNE FAIL_NMI_Control1 ; If the NMI occurs, it will run INX, ... RTI. That would increment X to 1, thus passing the test.
	INC <ErrorCode

	;;; Test 3 [NMI Control]: The NMI should occur when enabled during VBlank, if the VBlank flag is enabled. ;;;
	JSR DisableNMI
	LDX #0
	JSR WaitForVBlank
	JSR Clockslide_29780 ; Wait 1 frame.
	JSR EnableNMI
	CPX #1
	BNE FAIL_NMI_Control1
	INC <ErrorCode
	
	;;; Test 4 [NMI Control]: The NMI should NOT occur when enabled during VBlank, if the VBlank flag is disabled. ;;;
	JSR DisableNMI
	LDX #0
	JSR WaitForVBlank ; Wait for VBlank reads $2002, clearing the VBlank flag
	JSR EnableNMI
	JSR ClockslideFromWord
	.word 2269 ; wait long enough that VBlank should be over.
	CPX #0
	BNE FAIL_NMI_Control1
	INC <ErrorCode

	;;; Test 5 [NMI Control]: The NMI should NOT occur a second time if writing $80 to $2000 when the NMI flag is already enabled. ;;;
	JSR DisableNMI
	LDX #0
	JSR WaitForVBlank
	JSR Clockslide_29780 ; Wait 1 frame.
	JSR EnableNMI
	JSR EnableNMI	
	CPX #1
	BNE FAIL_NMI_Control2	; If X was 2, then the NMI ran twice, thus failing the test.
	INC <ErrorCode
	
	;;; Test 6 [NMI Control]: (previous test) but the NMI was enabled going into VBlank. ;;;
	; The NMI is enabled going into this test.
	LDX #0
	JSR Clockslide_29780 ; Wait 1 frame. (The NMI should happen in here)
	JSR EnableNMI ; (and the NMI should not happen a second time)
	CPX #1
	BNE FAIL_NMI_Control2	; If X was 2, then the NMI ran twice, thus failing the test.
	INC <ErrorCode
	
	;;; Test 7 [NMI Control]: The NMI should occur an additional time if you disable and then re-enable the NMI. ;;;
	JSR DisableNMI
	LDX #0
	JSR WaitForVBlank
	JSR Clockslide_29780 ; Wait 1 frame.
	JSR EnableNMI
	JSR DisableNMI
	JSR EnableNMI ; (and the NMI should happen a second time)
	CPX #2
	BNE FAIL_NMI_Control2
	INC <ErrorCode
	
	;;; Test 8 [NMI Control]: The NMI is polled before the write cycle of STA. ;;;
	; This means that there is a gap between enabling the NMI and the NMI occurring:
	
	; STA $2000
	; LDX #$10
	; [NMI]	
	
	; In this example, the interrupt is polled before the write cycle of STA. (the NMI was not yet enabled)
	; Then the NMI was enabled when the interrupt is polled during `LDX #$10`
	; Therefore, the NMI occurs after the LDX, instead of immediately after the STA.
	
	JSR DisableNMI
	LDX #0
	JSR WaitForVBlank
	JSR Clockslide_29780 ; Wait 1 frame.
	; Instead of using JSR EnableNMI, I need to actually write it all out here.
	LDA <PPUCTRL_COPY
	ORA #$80
	STA <PPUCTRL_COPY
	STA $2000
	LDX #$10
	CPX #$11
	BNE FAIL_NMI_Control2	; If the NMI happened before the LDX #$10 (incorrect), then X will be $11, thus failing the test.
	INC <ErrorCode

	;;; Test 9 [NMI Control]: The NMI is polled between write cycles of a read-modify-write instruction. ;;;

	JSR DisableNMI
	LDX #0
	JSR WaitForVBlank
	JSR Clockslide_29780 ; Wait 1 frame.
	; Instead of using JSR EnableNMI, I need to actually write it all out here.
	LDA <PPUCTRL_COPY
	STA $2002 ; prepare the PPU IO Bus
	INC $2000
	LDX #$10
	CPX #$11
	BEQ FAIL_NMI_Control2	; If the NMI happened after the LDX #$10 (incorrect), then X will be $10, thus failing the test.
	
	;; END OF TEST ;;
	JSR DisableNMI
	LDA #1
	RTS
;;;;;;;
FAIL_NMI_Control2:
FAIL_NMI_Timing:
	JSR DisableNMI
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_NMI_Timing:
	LDA #$84	; STY <$zp opcode
	STA $700
	LDA #Copy_Y
	STA $701
	LDA #$40	; RTI opcode
	STA $702
	; The NMI routine is now:
	; STY <Copy_Y
	; RTI	
	JSR DisableRendering
	LDX #0
	;;; Test 1 [NMI Timing]: Tests the timing of the NMI ;;;

TEST_NMI_Timing_Loop:
	TXA
	LDY #$80
	STA <Copy_Y
	LDY #1
	JSR VblSync_Plus_A
	; This next CPU cycle is synced with PPU cycle 1+A for this frame.
	JSR ClockslideFromWord
	.word 29700 ; stall until 80 CPU cycles until VBlank
	; Here's how this test works.
	; The NMI stores the value of Y somewhere.
	; Here's a series of INY instructions. The NMI will happen in the middle of these.
	JSR EnableNMI ; This takes 31 cycles.
	JSR Clockslide_49; NMI should be in 0 cycles.	
	INY
	INY
	INY
	INY
	LDY <Copy_Y
	STY <$50,X
	JSR DisableNMI
	INX	
	CPX #$0A
	BNE TEST_NMI_Timing_Loop ; loop until X=7
	; Address $50 should now look exactly like TEST_VBlank_Beginning_Expected_Results
	LDX #0
	; Check the first value to determine if the CPU/PPU Clock alignment affected the results.
	LDA <$50
	CMP #$03
	BEQ TEST_NMI_Timing_Loop3 ; Use this loop if the first value read was 3.
	; Assume if it wasn't 3, that it was 2.
TEST_NMI_Timing_Loop2:
	LDA <$50,X
	CMP TEST_NMI_Timing_Expected_Results+1,X ; The expected results shifted over by 1 ppu cycle.
	BNE FAIL_NMI_Timing
	INX
	CPX #$0A
	BNE TEST_NMI_Timing_Loop2
	BEQ TEST_NMI_Timing_End	
TEST_NMI_Timing_Loop3:
	LDA <$50,X
	CMP TEST_NMI_Timing_Expected_Results,X  ; The expected results.
	BNE FAIL_NMI_Timing
	INX
	CPX #$0A
	BNE TEST_NMI_Timing_Loop3
TEST_NMI_Timing_End:
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_NMI_Timing_Expected_Results:
	; With a single CPU/PPU clock alignment, this will be off by 1, starting at the $02 instead of the $03.
	.byte $03,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_NMI_Suppression:
	JSR PrepNMI_TimingTests
TEST_NMI_Suppression_Loop:
	TXA
	LDY #0
	JSR VblSync_Plus_A
	; This next CPU cycle is synced with PPU cycle 1+A for this frame.
	JSR ClockslideFromWord
	.word 29700 ; stall until 80 CPU cycles until VBlank
	JSR EnableNMI ; This takes 31 cycles.
	JSR Clockslide_45; NMI should be in 0 cycle.	
	LDA $2002
	ASL A ; Put VBlank flag in Carry
	TYA	; transfer Y to A (Y = 1 if the NMI happened)
	ROL A
	; A = (0000 00YV) where Y is set if the NMI occurred, and V is set if the VBlank flag is set.) 
	STA <$50,X
	JSR DisableNMI
	INX	
	CPX #$0A
	BNE TEST_NMI_Suppression_Loop ; loop until X=7
	LDX #1
TEST_NMI_Suppression_Loop2:
	LDA <$50,X
	CMP TEST_NMI_Suppression_Expected_Results,X  ; The expected result shifted over by 1 ppu cycle.
	BNE FAIL_NMI_Suppression
	INX
	CPX #3
	BNE TEST_NMI_Suppression_Skip
	INX
TEST_NMI_Suppression_Skip:
	CPX #6
	BNE TEST_NMI_Suppression_Skip2
	INX
TEST_NMI_Suppression_Skip2:
	CPX #$0A
	BNE TEST_NMI_Suppression_Loop2
TEST_NMI_Suppression_End:
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_NMI_Suppression_Expected_Results:
	; With a single CPU/PPU clock alignment, this will be off by 1.
	; skip reading the FF bytes. it could be 00 or 02. The final FF could be 01/03.
	; Bit 0 is the value read from $2002.7
	; Bit 1 is set if the NMI occurs.
	.byte $FF, $02, $02, $FF, $00, $01, $FF, $03, $03, $03
	
FAIL_NMI_Suppression:
FAIL_NMI_VBL_End:
	JSR DisableNMI
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;
	
TEST_NMI_VBL_End:
	JSR PrepNMI_TimingTests
	;;; Test 1 [NMI at VBlank End]: Tests the timing of the NMI as VBlank ends ;;;
	; Special thanks to blargg for figuring this stuff out.
TEST_NMI_VBL_End_Loop:
	TXA
	LDY #0
	JSR VblSync_Plus_A
	; This next CPU cycle is synced with PPU cycle 1+A for this frame.
	; VBlank ends in about 2273.333 CPU cycles.
	; So let's stall for 2200 cycles.
	JSR ClockslideFromWord
	.word 2252
	JSR EnableNMI	; NMI enable in 21 cycles.
	TYA
	STA <$50,X	; store in $50,X	
	JSR DisableNMI
	INX	
	CPX #$07
	BNE TEST_NMI_VBL_End_Loop ; loop until X=7
	; Address $50 should now look exactly like TEST_NMI_VBL_End_Expected_Results
	; Now let's do the same thing again, but with the NMI occurring after a 2-cycle NOP instead of the 4-cycle PLA.
	; The timing of the NMI occurring should be exactly the same despite the interrupt polling occurring on a different cycle.
	LDX #0
TEST_NMI_VBL_End_Loop2:
	TXA
	LDY #0
	JSR VblSync_Plus_A
	; This next CPU cycle is synced with PPU cycle 1+A for this frame.
	; VBlank ends in about 2273.333 CPU cycles.
	; So let's stall for 2200 cycles.
	JSR ClockslideFromWord
	.word 2267
	LDA #$80
	STA $2000
	NOP
	NOP
	LDA #0
	STA $2000
	TYA
	STA <$60,X	; store in $60,X	
	INX	
	CPX #$07
	BNE TEST_NMI_VBL_End_Loop2 ; loop until X=7
	; Address $60 should now look exactly like TEST_NMI_VBL_End_Expected_Results
	
	LDX #0
TEST_NMI_VBL_End_Loop3:
	LDA <$50,X
	CMP TEST_NMI_VBL_End_Expected_Results,X
	BNE FAIL_NMI_VBL_End
	LDA <$60,X
	CMP TEST_NMI_VBL_End_Expected_Results,X
	BNE FAIL_NMI_VBL_End
	INX
	CPX #$07
	BNE TEST_NMI_VBL_End_Loop3
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_NMI_VBL_End_Expected_Results:
	.byte $01, $01, $01, $00, $00, $00, $00
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_NMI_Disabled_VBL_Start:
	JSR PrepNMI_TimingTests
	;;; Test 1 [NMI Disabled at VBLank]: Tests the timing of the NMI if disabled right as VBlank occurs ;;;
TEST_NMI_Disabled_VBL_Start_Loop:
	TXA
	LDY #0
	JSR VblSync_Plus_A
	; This next CPU cycle is synced with PPU cycle 1+A for this frame.
	JSR ClockslideFromWord
	.word 29700 ; NMI in ~80 cycles
	JSR EnableNMI ; this takes 31 cycles
	JSR Clockslide_29	
	JSR DisableNMI	; NMI disabled in 21 cycles.
	TYA
	STA <$50,X	; store in $50,X	
	INX	
	CPX #$07
	BNE TEST_NMI_Disabled_VBL_Start_Loop ; loop until X=7
	; Address $50 should now look exactly like TEST_NMI_Disabled_VBL_Start_Expected_Results
	LDX #0
TEST_NMI_Disabled_VBL_Start_L2:
	LDA <$50,X
	CMP TEST_NMI_Disabled_VBL_Start_Expected_Results,X
	BNE FAIL_NMI_Disabled_VBL_Start
	INX
	CPX #3
	BNE TEST_NMI_Disabled_VBL_Skip
	INX
TEST_NMI_Disabled_VBL_Skip:
	CPX #$07
	BNE TEST_NMI_Disabled_VBL_Start_L2
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

	FAIL_NMI_Disabled_VBL_Start:
	JSR DisableNMI
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_NMI_Disabled_VBL_Start_Expected_Results:
						; A value of 00 means the NMI did not occur. 01 means it did.
						; This $FF could be a 00, or a 01, so skip it in the evaluation.
	.byte $00, $00, $00, $FF, $01, $01, $01
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

PREP_SpriteZeroHit:
	LDA #0
	STA <dontSetPointer
	JSR PrintCHR
	.word $2001 ; At address $2001
	.byte $FC, $FF
	JSR ResetScroll
	JSR ClearPage2 ; $200 to $2FF = $FF
	JSR InitializeSpriteZero
	;    Ypos, CHR, Att, XPos
	.byte $00, $FC, $00, $08
	; InitializeSpriteZero updates the return address, returning here:
	JSR WaitForVBlank
	RTS
;;;;;;;

FAIL_Sprite0Hit_Behavior1:
	JMP FAIL_Sprite0Hit_Behavior

TEST_Sprite0Hit_Behavior:
	; Some prep.
	JSR PREP_SpriteZeroHit
	
	;;; Test 1 [Sprite Zero Hit Behavior]: Does a sprite zero hit occur in a situation in which it should? ;;;
	; What is a sprite zero hit?
	; Every slot in Object Attribute Memory (OAM) can be numbered from 0 to 63.
	; The object in slot zero will be referred to as "Sprite Zero".
	; The "CHR" byte in OAM determines which index from the pattern table to use for the graphics.
	; Each pixel drawn will take 2 bits from the pattern data, and if the value is 00, it will be rendered with "the background color".
	; If the 2 bits are 01, 10, or 11, then this pixel will be drawn with color 1, 2, and 3 of the specified color palette respectively. (with color 0 being the background color)
	; Let's refer to any pixel that is using a non-background-color as a "solid pixel".
	; Keep in mind, this "solid pixel" terminology is only referring to the 2 bits from the pattern data, and has nothing to do with the actual colors drawn.
	; A "sprite zero hit" occurs when the following happens:
	; A solid pixel of sprite zero is drawn on the same pixel as a solid pixel of the background.
	; And if a sprite zero hit was detected, bit 6 of address $2002 is set, similar to how the VBlank flag is using bit 7 of the same address.
	
	; So let's work this one out.
	; A solid white square has been placed at VRAM address $2001. (We reset the scroll with the value $2000, so this square is 8 pixels to the right of the upper left of the screen)
	; We have initialized Sprite Zero as a white square, and set it's screen coordinates to ($08, $00) which should overlap the box. (But it will be 1 pixel lower)
	; Therefore, a solid pixel of Sprite Zero is guaranteed to overlap a solid pixel of this white square in the background.
	
	JSR EnableRendering_S ; start rendering sprites!
	LDX #02
	STX $4014 ; OAM DMA
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and the sprite zero hit to occur. (we're not going for precise timing on this test. Just to see if it happens.)
	LDA $2002	; Bit 6 should be set, since the sprite zero hit should have occurred.
	AND #$40
	BEQ FAIL_Sprite0Hit_Behavior1
	INC <ErrorCode

	;;; Test 2 [Sprite Zero Hit Behavior]: Sprite zero hits should not happen if Background Rendering is disabled. ;;;
	JSR DisableRendering_BG ; only disable rendering the background.
	JSR WaitForVBlank
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should not occur, for the background is not rendering.)
	LDA $2002	; Bit 6 should NOT be set, since the sprite zero hit should not have occurred.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior1
	INC <ErrorCode

	;;; Test 3 [Sprite Zero Hit Behavior]: Sprite zero hits should not happen if Sprite Rendering is disabled. ;;;
	JSR WaitForVBlank
	JSR EnableRendering_BG ; enable the background
	JSR DisableRendering_S ; and disable sprites
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should not occur, for sprites are not rendering.)
	LDA $2002	; Bit 6 should NOT be set, since the sprite zero hit should not have occurred.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior1
	INC <ErrorCode

	;;; Test 4 [Sprite Zero Hit Behavior]: Sprite zero hits should not happen if both sprites and background Rendering are disabled. ;;;
	JSR WaitForVBlank
	JSR DisableRendering_BG ; enable the background
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should not occur, for rendering is disabled.)
	LDA $2002	; Bit 6 should NOT be set, since the sprite zero hit should not have occurred.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior1
	INC <ErrorCode
	
	;;; Test 5 [Sprite Zero Hit Behavior]: Sprite zero hits should not happen if sprite zero is completely transparent. ;;;
	JSR WaitForVBlank
	JSR EnableRendering  ; enable the background and sprites.
	JSR InitializeSpriteZero ; Init sprite zero with a completely transparent sprite. (All pixels are background-color)
	;    YPos, CHR, Att, XPos
	.byte $00, $24, $00, $08
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should not occur, for sprite zero as no solid pixels.)
	LDA $2002	; Bit 6 should NOT be set, since the sprite zero hit should not have occurred.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior
	INC <ErrorCode	
	
	;;; Test 6 [Sprite Zero Hit Behavior]: Sprite zero hits can happen at X=254. (verify for the next test) ;;;
	JSR WaitForVBlank	
	JSR PrintCHR
	.word $201F ; At address $201F
	.byte $FC, $FF
	JSR ResetScroll
	JSR InitializeSpriteZero
	;    YPos, CHR, Att, XPos
	.byte $00, $FC, $00, $FE
	JSR WaitForVBlank
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should occur.)
	LDA $2002	; Bit 6 should be set, since the sprite zero hit should have occurred.
	AND #$40
	BEQ FAIL_Sprite0Hit_Behavior
	INC <ErrorCode
	
	;;; Test 7 [Sprite Zero Hit Behavior]: Sprite zero hits cannot happen at X=255. ;;;
	JSR WaitForVBlank	
	JSR InitializeSpriteZero
	;    YPos, CHR, Att, XPos
	.byte $00, $FC, $00, $FF
	JSR WaitForVBlank
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should not occur, for sprite zero is at X=255.)
	LDA $2002	; Bit 6 should NOT be set, since the sprite zero hit should not have occurred.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior
	INC <ErrorCode

	;;; Test 8 [Sprite Zero Hit Behavior]: Sprite zero hits should not happen if sprite zero is at X=0, and the PPU's 8 pixel mask is enabled (show BG, no sprite). ;;;
	JSR WaitForVBlank
	JSR PrintCHR
	.word $2000 ; At address $2000
	.byte $FC, $FF
	JSR ResetScroll
	JSR EnableRendering  ; enable the background and sprites.
	LDA #$1A
	STA $2001 ; enable the background in the left 8 pixels, but not sprites
	JSR InitializeSpriteZero
	;    YPos, CHR, Att, XPos
	.byte $00, $FC, $00, $00
	JSR WaitForVBlank
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should not occur, for sprite zero is masked away.)
	LDA $2002	; Bit 6 should NOT be set, since the sprite zero hit should not have occurred.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior
	INC <ErrorCode	
	BNE TEST_Sprite0Hit_Behavior_Continued ; branch always around this fail condition.
	
FAIL_Sprite0Hit_Behavior:
	JSR ClearOverscanNametable
	JSR WaitForVBlank
	JSR DisableRendering_S
	JSR EnableRendering_BG
	JMP TEST_Fail
	
TEST_Sprite0Hit_Behavior_Continued:
	;;; Test 9 [Sprite Zero Hit Behavior]: Sprite zero hits should not happen if sprite zero is at X=0, and the PPU's 8 pixel mask is enabled (show sprite, no BG). ;;;
	JSR WaitForVBlank
	LDA #$1C
	STA $2001 ; enable the sprites in the left 8 pixels, but not BG
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should not occur, for sprite zero is masked away.)
	LDA $2002	; Bit 6 should NOT be set, since the sprite zero hit should not have occurred.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior
	INC <ErrorCode	

	;;; Test A [Sprite Zero Hit Behavior]: Despite the 8 pixel mask, if the sprite has visible pixels beyond the mask (X>0, X<8) the Sprite Zero Hit occurs. ;;;
	JSR WaitForVBlank
	JSR InitializeSpriteZero
	;    YPos, CHR, Att, XPos
	.byte $00, $FC, $00, $01	; Xpos = 1
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should occur, for some sprite zero is visible.)
	LDA $2002	; Bit 6 should be set, since the sprite zero hit should have occurred.
	AND #$40
	BEQ FAIL_Sprite0Hit_Behavior
	INC <ErrorCode	

	;;; Test B [Sprite Zero Hit Behavior]: Sprite zero hits can happen at Y=238. (verify for the next test) ;;;
	JSR WaitForVBlank	
	JSR PrintCHR
	.word $23A1 ; At address $23A1
	.byte $FC, $FF	; solid white square.
	JSR ResetScroll
	JSR InitializeSpriteZero
	;    YPos, CHR, Att, XPos
	.byte 238, $FC, $00, $08
	JSR WaitForVBlank
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_29780 ; Wait an entire frame, since this sprite is at the bottom of the screen. (Sprite Zero hit should occur.)
	LDA $2002	; Bit 6 should be set, since the sprite zero hit should have occurred.
	AND #$40
	BEQ FAIL_Sprite0Hit_Behavior
	INC <ErrorCode
	
	;;; Test C [Sprite Zero Hit Behavior]: Sprite zero hits cannot happen at Y>=239. ;;;
	JSR WaitForVBlank	
	JSR InitializeSpriteZero
	;    YPos, CHR, Att, XPos
	.byte 239, $FC, $00, $08
	JSR WaitForVBlank
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_29780 ; Wait an entire frame, since this sprite is at the bottom of the screen. (Sprite Zero hit should NOT occur.)
	JSR Clockslide_500 ; wait a few more scanlines just to be sure.
	LDA $2002	; Bit 6 should NOT be set, since the sprite zero hit should not have occurred.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior2
	INC <ErrorCode

	;;; Test D [Sprite Zero Hit Behavior]: Sprite Zero Hit test with a sprite that isn't a solid 8x8 square. ;;;
	; If this test fails, it could be for one of two reasons.
	; Either, A: Your sprites are being rendered one scanline higher than they should be. (Though I assume if it passes test C that's not the case)
	; Or B: Your sprite zero hit detection isn't actually checking for "solid pixels" overlapping.
	JSR WaitForVBlank
	JSR PrintCHR
	.word $2002 ; At address $2001
	.byte $E1, $FF ; $E1 is a full 8x8 square with a single pixel missing around the middle of it.
	JSR ResetScroll
	JSR InitializeSpriteZero
	;    YPos, CHR, Att, XPos
	.byte $02, $C0, $00, $13	; CHR $C0 is a 1x1 pixel dot. Position ($13, $02) should be lined up perfectly so this one dot sprite falls in the 1x1 hole of the tile.
	STX $4014 ; OAM DMA (we want to keep OAM refreshed for these tests)
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and a few scanlines to render. (Sprite Zero hit should miss, since the visible pixel of the sprite isn't overlapping the tile's visible pixels)
	LDA $2002	; Bit 6 should NOT be set, since the sprite zero hit should not have occurred.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior2
	INC <ErrorCode	
	
	;;; Test E [Sprite Zero Hit Behavior]: The sprite zero hit flag is not set until the PPU cycle in which the dot is drawn. ;;;
	JSR WaitForVBlank
	JSR InitializeSpriteZero
	;    YPos, CHR, Att, XPos
	.byte $00, $FC, $00, $FE
	JSR DisableRendering
	LDA #0
	JSR VblSync_Plus_A
	; The sprite zero hit will occur at X=254 of scanline 1. (cycle 255 of scanline 1, since the screen isn't rendering until cycle 1)
	; We are now synced with dot 1 of scanline 241. (Scanline 261 is the final one before looping back to scanline 0)
	; Every scanline is 341 PPU cycles.
	; (21 scanlines plus scanline 0) * PPU cycles per line + cycles into line 1 before the sprite zero hit =
	; (21+1)*341 + 253 ppu cycles until the sprite zero hit =
	; 7756 ppu cycles until the sprite zero hit.
	; There are 3 PPU cycles for every CPU cycle
	; 2585.33 CPU cycles until the sprite zero hit.
	STX $4014 ; OAM DMA ; 4 + 514 CPU cycles. 2067.33 CPU cycles left.
	JSR EnableRendering ; +30 CPU cycles. 2037.33 CPU cycles left.
	JSR ClockslideFromWord
	.word 2032 ; 5.33 CPU cycles left.
	LDA $2002	; This should read 1 CPU cycles *BEFORE* the sprite zero hit flag is set.
	AND #$40
	BNE FAIL_Sprite0Hit_Behavior2
	LDA #0
	JSR VblSync_Plus_A
	STX $4014 ; OAM DMA ; + 514 CPU cycles. 2071.33 CPU cycles left.
	JSR EnableRendering ; +30 CPU cycles. 2041.33 CPU cycles left.
	JSR ClockslideFromWord
	.word 2032 ; 5.33 CPU cycles left.
	NOP ; 3.33 CPU cycles left.
	NOP ; 1.33 CPU cycles left. (I chose to add an extra NOP here, in case CPU/PPU alignment affects the timing of this flag when reading $2002.)
	LDA $2002	; This should read 2 CPU cycles *AFTER* the sprite zero hit flag is set.
	AND #$40
	BEQ FAIL_Sprite0Hit_Behavior2	
	;; END OF TEST ;;
	JSR ClearOverscanNametable
	LDA #1
	RTS
;;;;;;;
FAIL_Sprite0Hit_Behavior2:
	JMP FAIL_Sprite0Hit_Behavior
;;;;;;;;;;;;;;;;;

FAIL_ArbitrarySpriteZero1:
	JMP FAIL_ArbitrarySpriteZero

TEST_ArbitrarySpriteZero:
	;;; Test 1 [Arbitrary Sprite Zero]: Sprite 0 should trigger a sprite zero hit. No other sprite should. ;;;
	JSR PREP_SpriteZeroHit
	JSR EnableRendering_S ; start rendering sprites!
	JSR OAMDMAWithPage2 ; OAM DMA
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and the sprite zero hit to occur. (we're not going for precise timing on this test. Just to see if it happens.)
	LDA $2002	; Bit 6 should be set, since the sprite zero hit should have occurred.
	AND #$40
	BEQ FAIL_ArbitrarySpriteZero1
	LDX #1
TEST_ArbitrarySpriteZeroLoop:
	JSR ClearPage2
	JSR WaitForVBlank
	JSR InitializeSpriteX
	;    YPos, CHR, Att, XPos
	.byte $00, $FC, $00, $08
	JSR OAMDMAWithPage2 ; OAM DMA
	JSR Clockslide_3000 ; Wait long enough for VBlank to be over, and the sprite zero hit to occur. (we're not going for precise timing on this test. Just to see if it happens.)
	LDA $2002	; Bit 6 should be set, since the sprite zero hit should have occurred.
	AND #$40
	BNE FAIL_ArbitrarySpriteZero1
	INX
	CPX #64
	BNE TEST_ArbitrarySpriteZeroLoop
	INC <ErrorCode	
	
	;;; Test 2 [Arbitrary Sprite Zero]: The first processed sprite of a scanline is treated as "sprite zero". ;;;
	; This test is a bit tricky to understand. Let's break down the sprite evaluation process by which ppu cycles in a scanline are doing which task.
	; PPU cycle >= 1 && PPU cycle <= 64: clear Secondary-OAM.
	; PPU cycle >= 65 && PPU cycle <= 256: Sprite evaluation
	; PPU cycle >= 257 && PPU cycle <= 320: Shift register initialization. (Every one of these cycles also clears PPUOAMAddress to 0.)
	;
	; Keep in mind, on scanline n, we're processing the OAM data in preparation for scanline n+1.
	; (So the sprites drawn on, for example, scanline 6 were evaluated during the rendering of scanline 5.)
	;
	; Let's take a deep look into how Sprite Evaluation works on any given scanline. (PPU cycle >= 65 && PPU cycle <= 256)
	; for odd ppu cycles: read index "PPUOAMAddress" of OAM. Let's call the value read "S"
	;	- "PPUOAMAddress" is the value set by writing to $2003.
	;	- for our example here, assume PPUOAMAddress is zero, reset during the shift register initialization from the previous scanline.
	; for even cycles: Evaluate "S" and determine if this sprite should be drawn on the next scanline.
	;	- Depending on how the evaluation goes, modify PPUOAMAddress. Typically increment by 1 or 4. (actually "it's complicated", but that's for a different test.)
	; Let's focus on the even cycles.
	; First of all, if Secondary-OAM is full, the behavior is different. Let's focus on when Secondary-OAM is not full.
	; STEP 1: Check that the Y position of this object is in range of this scanline.
	;	- The value checked here is "S", which was read in the previous PPU cycle. In this example, "S" should be index 0 of OAM, since PPUOAMAddress was cleared in the previous scanline.
	;	- If the current scanline number-"S" is positive, and less than 8 (or 16 if the sprites are using the 8 by 16 mode) then this object is in range for this scanline.
	;	- That previous sentence was just a verbose way of calculating "yes, this object should be rendered on the next scanline".
	;	- Now, if Secondary-OAM is not full (in this example it is still empty, so yeah- it's not full) we know this object will be in the next scanline, so add it to Secondary-OAM.
	;	- In addition to being added to Secondary-OAM, if this is PPU cycle 66 of a scanline, it is assumed that we are processing sprite zero, so raise a flag indicating sprite zero exists on the next scanline.
	; STEP 2 to 4: Read "S" as the CHR data, attributes, and X position respectively. (each of these steps happen 2 ppu cycles after the previous step, since we need to read "S" from OAM again)
	;	- There's actually some wild stuff going on with the X position, but that's for a different test.
	;
	; So to recap, read the Y position, and on the following cycle, see if it's in range. If it is, and this is PPU cycle 66 of a given scanline, raise a flag indicating sprite zero exists on the next scanline.
	; - this "flag" essentially says, Secondary-OAM index 0 is "Sprite Zero", as in, a Sprite Zero hit will occur if a "solid pixel" of "sprite zero" overlaps a "solid pixel" of the background.
	; - which is, again, a really verbose way of saying "run a check for a sprite zero hit next scanline" if the value of "S" on ppu cycle 66 was in range for this scanline. 
	;
	; Duh. If you've implemented sprite zero hits, you should be following along. 
	; Perhaps that "flag" isn't the exact way your emulator checks if a sprite is "sprite zero", but it will make sense in a moment why I'm phrasing it this way.
	;
	; What happens if you write to $2003 after the "Shift register initialization" and before "Sprite evaluation"?
	; Well, PPUOAMAddress won't be $00 when sprite evaluation begins.
	; So the first sprite processed on cycle 66 won't necessarily be index zero of OAM.
	; But if "S" is in range of the scanline, and it's cycle 66, then the next scanline will consider Secondary-OAM index 0 as "sprite zero", even if it isn't OAM index 0.
	;
	; In other words, it *is* possible for an object that isn't OAM index 0 to trigger a sprite 0 hit!

	; On a completely unrelated topic, writing to $2003 is all sorts of jank, and I need my test here to prevent that "jankiness" from ruining the results.
	; This behavior appears to only happen on CPU/PPU clock alignment 3:
	; writing to $2003 can copy 8 bytes of OAM from $20 to $27, and paste these values at:
	; The old PPUOAMAddress & $F8
	; The new PPUOAMAddress & $F8
	; So we also want to the 8 values starting at $20 to match the 8 values we want at the new PPUOAMAddress

	; Since this test is a doozy, I will comment every line and explain why I'm doing this.
	JSR ClearPage2				; Let's clear page 2. I'm using page 2 for the OAM DMA, so OAM will be a copy of $200 - $2FF
	JSR WaitForVBlank			; Wait for VBlank. I'm going to disable rendering next, and I'd prefer if I waited for VBlank to do that.
	JSR DisableRendering		; Rendering is now disabled. Rendering needs to be disabled for the upcoming VblSync_Plus_A subroutine to work properly.
	LDX #32						; Let's initialize Sprite 32 at screen coordinates ($08, $00)
	JSR InitializeSpriteX		; This subroutine reads the following 4 bytes, and adjusts the return address accordingly, so the following 4 bytes are not executed.
	.byte $00, $FC, $00, $08	; Y Position, Pattern Table Index, Attributes, X position  
	LDX #8						; Let's also initialize Sprite 8 with the same values, so the $2003 corruption doesn't break anything.
	JSR InitializeSpriteX		; This subroutine reads the following 4 bytes, and adjusts the return address accordingly, so the following 4 bytes are not executed.
	.byte $00, $FC, $00, $08	; Y Position, Pattern Table Index, Attributes, X position  
	LDA #0						; A=0, since this next subroutine syncs to PPU cycle A of VBlank, and I want to sync to cycle 0.
	JSR VblSync_Plus_A  		; Sync the next CPU cycle to PPU cycle 0 of VBlank. (cycle 1 of scanline 241)
								; The CPU is now at PPU cycle 0 of VBlank.
								; Let's calculate how many CPU cycles remain until scanline 0 is being rendered.
								; We're on dot 1 of scanline 241. The final dot before scanline 0 is dot 341 of scanline 261
								; There are 341 PPU cycles per scanline
								; (341 * 21)-1 = 7160 PPU cycles until dot 0 of scanline 0.
								; 3 PPU cycles per 1 CPU cycle. 7160/3 = 2386.66 CPU cycles.
								; So let's count CPU cycles. We have 2386 cycles until dot 0, which is when we want to write to $2003 to update PPUOAMAddress
	LDA #02						; (+2 CPU cycles)   A = 2, so the OAM DMA will use page 2
	STA $4014					; (+518 CPU cycles) Run the OAM DMA with page 2.
	LDA #32*4					; (+2 CPU cycles) Load A with 32*4 (128, or $80) which is the OAM address for the object we initialized.
	JSR EnableRendering			; (+30 CPU cycles) Enable rendering of both the background and sprites, so the sprite zero hit can occur.
								; After setting up sprite 8 and running the OAM DMA, we have 1596 CPU cycles remaining before cycle 0 of scanline 0.
	JSR ClockslideFromWord
	.word 1830			; (+1830 CPU cycles) This function just stalls for 1830 CPU cycles, so we should be slightly after cycle 0 of scanline 0.
	STA $2003					; Store A ($80) at PPUOAMAddress. (and probably copy 8 instances of $FF from OAM[$00] to OAM[$20], which won't break anything)
								; Now, the sprite evaluation will occur with sprite 8 getting processed first.
								; Since this object is the first one processed, PPU cycle 66 will check if it is in range of the current scanline.
								; and if it is (it is), it will be treated as sprite zero for the purposes of triggering a sprite zero hit, despite being sprite 8.
	JSR Clockslide_500			; Wait a few scanline for this entire sprite to be drawn
	LDA $2002					; Read PPUSTATUS
	AND #$40					; mask away every bit except the Sprite Zero Hit flag.
	BEQ FAIL_ArbitrarySpriteZero; If bit 6 was zero, the sprite zero hit did not occur, thus failing the test.
	JSR Clockslide_29780		; Let's wait an entire frame and check again to weed out potential false positives.
	LDA $2002					; Read PPUSTATUS
	AND #$40					; mask away every bit except the Sprite Zero Hit flag.
	BNE FAIL_ArbitrarySpriteZero; If bit 6 was non-zero, the sprite zero hit did occur, thus failing the test.
	
	INC <ErrorCode			; And if we passed this, increment the error code for the next test.
	
	;;; Test 3 [Arbitrary Sprite Zero]: Misaligned OAM can properly draw a sprite, and yes, it can even trigger a sprite zero hit. ;;;
	; So in that previous test, PPUOAMAddress manually set to a non-zero value just before sprite evaluation. However, this value was a multiple of 4, so it wasn't too complicated.
	; Now things are getting complicated, because we need to talk about what happens in sprite evaluation if PPUOAMAddress is NOT a multiple of 4.
	;	- I am referring to this as "misaligned OAM"
	;	- To be clear, there is also some very specific behavior with misaligned OAM (if the y position is NOT in range) that cannot be checked with sprite zero hits.
	;	- That will be tested in a different test.
	; Let's begin with a misaligned object that passes the "Y Position in range of scanline check"
	; Let's write all of this at $0221.
	; Keep in mind, the OAM attribute byte doesn't have bits 2, 3, or 4, and since we're misaligned, now our CHR Pattern is missing those bits.
	; The CHR Pattern of our choice is essentially bitwise ANDed with $E3.
	; That's why tile $E3 in the pattern data is just a full square.
MisalignedOAM_SpriteZeroTest:   ; I re-use this code in the Misaligned OAM test.
Address2004_SpriteZeroTest:     ; I also re-use this code in the $2004 behavior test.
	JSR ClearPage2				; Same as above. Clear page 2.
	JSR WaitForVBlank			; Same as above. Wait for VBlank.
	JSR DisableRendering		; Same as above. Disable rendering for the VBL Sync subroutine.
	LDX #$81					; We're going to write this at OAM $81
	JSR InitializeOAMAddrX		; Similar to the other subroutine, but this one doesn't multiply X by 4.
	.byte $00, $E3, $00, $08	; Same as above. These bytes don't get executed. Use pattern $E3.
	LDX #$21					; We're going to write this at OAM $21, so the $2003 corruption doesn't break anything.
	JSR InitializeOAMAddrX		; Similar to the other subroutine, but this one doesn't multiply X by 4.
	.byte $00, $E3, $00, $08	; Same as above. These bytes don't get executed. Use pattern $E3.
	LDA #0						; Same as above. Sync to ppu cycle 0 of VBlank. 
	JSR VblSync_Plus_A  		; Same as above. Sync to ppu cycle 0 of VBlank. 
								; Same as above. We have 2386 cycles until dot 0 of scanline 0.	
	LDA #02						; Same as above. A=2 for the OAM DMA.
	STA $4014					; Same as above. Run the OAM DMA with page 2.
	LDA #$81					; Load A with $81, which we will write to $2003 to offset the OAM address.
	JSR EnableRendering			; Same as above. Enable rendering sprites + background.
	JSR ClockslideFromWord
	.word 1830			; Same as above, except we're 1 CPU cycle earlier than last time. (3 PPU cycles)
	STA $2003					; Store A ($81) at a mirror of PPUOAMAddress. (and probably copy 8 instances of $FF from OAM[$00] to OAM[$20], which won't break anything)
	JSR Clockslide_500			; Same as above. Wait a few scanline for this entire sprite to be drawn
	LDA $2002					; Read PPUSTATUS
	AND #$40					; Same as above. mask away every bit except the Sprite Zero Hit flag.
	BEQ FAIL_ArbitrarySpriteZero; Same as above. If bit 6 was zero, the sprite zero hit did not occur, thus failing the test.
	
	;; END OF TEST ;;
	JSR ClearOverscanNametable
	LDA #1
	RTS
;;;;;;;
	
FAIL_ArbitrarySpriteZero:
FAIL_SprOverflow:
FAIL_MisalignedOAM:
FAIL_Address2004:
	JSR ClearOverscanNametable
	JSR WaitForVBlank
	JSR DisableRendering_S
	JSR EnableRendering_BG
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

SpriteOverflowLUT:
	.byte $00, $FC, $00, $80
	; Y position = $00 (top of screen)
	; Pattern = $FC (solid white square)
	; Attributes = 0 (not flipped, palette 0)
	; X Position = $80 (middle of screen)

TEST_SprOverflow_Behavior:
	;;; Test 1 [Sprite Overflow Behavior]: 9 sprites in a single scanline will set the Sprite Overflow Flag. ;;;
	JSR VerifySprOverflowFlag ; This is in a subroutine so I can re-use these bytes elsewhere.
	BEQ FAIL_SprOverflow
	INC <ErrorCode	
	
	;;; Test 2 [Sprite Overflow Behavior]: The Sprite Overflow Flag is NOT the same thing as the CPU's V flag. ;;;
	; The first emulator I ever made was making this mistake, ha! I doubt anybody is making this mistake, but I'll test for it anyway.
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; Set up OAM so objects 0 through 8 exist on scanline 1.
	CLV	; Clear CPU V flag
	JSR Clockslide_3000 ; wait long enough for these to render.
	BVS FAIL_SprOverflow ; The CPU V flag should not have been set by the PPU.
	CLV	; Likewise, clearing this will not clear the Sprite Overflow flag.
	LDA $2002
	AND #$20 ; Bit 5 holds the sprite overflow flag
	BEQ FAIL_SprOverflow
	INC <ErrorCode		
	
	;;; Test 3 [Sprite Overflow Behavior]: 8 sprites in a single scanline will not set the Sprite Overflow Flag. ;;;
	LDA #$FF
	STA $200	; move sprite zero to Y=$FF (does not get rendered ever)
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; Set up OAM so objects 0 through 7 exist on scanline 1.
	JSR Clockslide_3000 ; wait long enough for these to render.
	LDA $2002
	AND #$20 ; Bit 5 holds the sprite overflow flag. (in this case, not set because only 8 sprites existed on the busiest scanline)
	BNE FAIL_SprOverflow
	INC <ErrorCode		
	
	;;; Test 4 [Sprite Overflow Behavior]: Sprite evaluation occurs even if ONLY the background is rendering. ;;;
	JSR sprOverflow_Setup
	JSR EnableRendering_BG	; Enable just the background.
	JSR Clockslide_3000 ; wait long enough for these to evaluate.
	LDA $2002
	AND #$20 ; Bit 5 holds the sprite overflow flag
	BEQ FAIL_SprOverflow
	
	;; END OF TEST ;;
	JSR ClearOverscanNametable
	LDA #1
	RTS
;;;;;;;
	
sprOverflow_Setup:
	JSR ClearPage2
	LDA #0
	TAX
	TAY
SprOverflow_PrepLoop:
	LDA SpriteOverflowLUT, Y
	STA $200, X
	INX
	INY
	CPY #4
	BNE SprOverflow_Prep1
	LDY #0
SprOverflow_Prep1:
	CPX #4*9
	BNE SprOverflow_PrepLoop
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; Set up OAM so objects 0 through 8 exist on scanline 1.
	RTS
	
MisalignedOAM_Test:
	JSR WaitForVBlank
	JSR OAMDMAWithPage2
	JSR DisableRendering
	LDA #0
	JSR VblSync_Plus_A
	; Sync to dot 0 of VBlank

	JSR OAMDMAWithPage2
	JSR EnableRendering
	JSR ClockslideFromWord
	.word 1816
	RTS
;;;;;;;

FAIL_MisalignedOAM_Behavior_PLA:
	PLA
	PLA
FAIL_MisalignedOAM_Behavior:
	JMP FAIL_MisalignedOAM
	
TEST_MisalignedOAM_Evaluate:
	JSR Clockslide_500			; Wait long enough for the ppu to draw every scanline in which these objects are relevant.
	LDA $2002					; Read PPUSTATUS, putting the sprite overflow flag in bit 5.
	AND #$20 					; mask away bit 5. The result should be A = $20, since the sprite overflow flag *should* be set.
	BEQ FAIL_MisalignedOAM_Behavior_PLA
	INC <ErrorCode
	RTS
;;;;;;;
	
TEST_MisalignedOAM_Behavior:
	; Let's talk about what happens when you misalign the PPU OAM Address immediately before sprite evaluation, and how this changes the behavior of sprite evaluation.
	;;; Test 1 [Misaligned OAM Behavior]: Misaligned OAM can properly draw a sprite and trigger a sprite zero hit (Misaligned OAM "+1 behavior"). ;;;
	; This is genuinely the exact same test as [Arbitrary Sprite Zero] test 3.
	; Please see [Arbitrary Sprite Zero] test 3 for an explanation.
	; If this doesn't work, then it is assumed misaligned OAM is not working at all.
	JSR PREP_SpriteZeroHit			
	JSR MisalignedOAM_SpriteZeroTest
	LDX #1
	STX <ErrorCode
	CMP #1
	BNE FAIL_MisalignedOAM_Behavior
	; This test also relies on proper Sprite Overflow Flag emulation, so let's check that one too.
	JSR TEST_SprOverflow_Behavior
	LDX #1
	STX <ErrorCode
	CMP #1
	BNE FAIL_MisalignedOAM_Behavior
	INC <ErrorCode	
	
	;;; Test 2 [Misaligned OAM Behavior]: Misaligned OAM "+4 behavior" Offset by 1" ;;;	
	; Misaligned OAM should stay misaligned until an object's Y position is out of the range of this scanline, at which point the OAM address is incremented by 4 and bitwise ANDed with $FC.
	
	; In the "Arbitrary Sprite Zero" test, I said the following:
	; 	- Depending on how the evaluation goes, modify PPUOAMAddress. Typically increment by 1 or 4. (actually "it's complicated", but that's for a different test.)
	; Well, it's time for that test! 
	; When evaluating if the Y position of an object is in range for the scanline, if it *isn't* in range, the following occurs.
	; PPUOAMAddress += 4
	; PPUOAMAddress &= $FC
	;
	; This bitwise AND masks away the lower 2 bits, and it's not super common to see emulated.
	; If OAM is always aligned, then this bitwise AND seemingly does nothing.
	; In pretty much every case, the OAM address will always be a multiple of 4 when reading the Y position from OAM. 
	; Hence, adding 4 to this address when an object's Y position is not in range would take it to another multiple of 4. The bitwise AND makes no affect.
	;
	; However, if the OAM address is not a multiple of 4 when this bitwise AND occurs, it will re-align the PPUOAMAddress with a multiple of 4.
	; Let's study a series of bytes in OAM and how this works.
	; I'll put square brackets around the first object to be evaluated, and curly braces around the second. 
	; Try visualizing it like a Venn diagram: [A {B] C} where "A" are bytes exclusive to the first object, "B" are bytes that are shared, and "C" are bytes exclusive to the following object to get processed.
	; If OAM is aligned, it might look like this:
	; (OAM Address $80): [$80, $FC, $00, $08,] {$00, $FC, $00, $08}
	; Where that first byte ($80) is not in range of the scanline, so PPUOAMAddress is incremented by 4 and bitwise ANDed with $FC. The result takes PPUOAMAddress to $84.
	; This is the expected behavior, but when OAM is misaligned, these objects "overlap", sharing bytes. What would have been the X position of the first object becomes the Y position of the second:
	; If OAM is misaligned +1, it might look like this.
	; (OAM Address $80): $FF, [$80, $FC, $00, {$08,] $00, $FC, $00,} $08
	; Where that first byte ($80) is not in range of the scanline. The result still takes PPUOAMAddress to $84 (where the value is $08), due to the bitwise AND.
	; If OAM is misaligned +2, it might look like this.
	; (OAM Address $80): $FF, $FF, [$80, $FC, {$00, $08,] $00, $FC,} $00, $08
	; Where the same thing applies. PPUOAMAddress is now $84.
	; If OAM is misaligned +3, it might look like this.
	; (OAM Address $80): $FF, $FF, $FF, [$80, {$FC, $00, $08,] $00,} $FC, $00, $08
	; Where the same thing applies. PPUOAMAddress is now $84.
	; And if OAM is misaligned +4, then it's actually aligned again.
	; (OAM Address $80): $FF, $FF, $FF, $FF, [$80, $FC, $00, $08,] {$00, $FC, $00, $08}

	; So to recap, if the Y position *is* in range, then PPUOAMAddress is incremented by 1. Otherwise, add 4 to PPUOAMAddress, and mask away the lower 2 bits of PPUOAMAddress.
	; This results in OAM becoming "re-aligned".
	; And we can test for this behavior by misaligning OAM, having it get re-aligned, and then putting 9 objects on a single scanline to set the Sprite Overflow flag.
	; If the behavior does not match the console, then the data processed will intentionally be set up such that the sprite overflow flag doesn't get set.
	
	; To assist in debugging, the sprite evaluation for all of these tests will occur on scanline 0, and will be the first objects evaluated, starting at dot 65.
	
	; So to recap in simpler terms,
	; If the value read as the Y position *is* in range, just add 1 to the OAM address.
	; If the value read as the Y position is *not* in range, just add 4 to the OAM address and bitwise AND the OAM address with $FC.
	
	; Copy data from a look up table to address $280
	LDX #0
TEST_MisalignedOAM_P4_Y_1_Loop:
	LDA MisalignedOAM_Y_LUT_Off1,X
	STA $200, X
	INX
	CPX #41
	BNE TEST_MisalignedOAM_P4_Y_1_Loop
	JSR MisalignedOAM_Test		; Sync with (approximately) dot 0 of scanline 0.
	LDA #1			; The data we want to process in OAM first is at address 1.
	STA $2002		; Write this to $2002 to prime to PPU IO bus.
	LDX #$10		; We're going to write to $2003 with an offset, as a means to prevent the $2003 corruption.
	STA $20F3, X	; The dummy read prepared the CPU data bus with the value read from the PPU IO bus. Now the early write to $2003 will be #01, the same as the intended write.

	; Okay, so here's how these objects get processed.
	; OAM $01: [$00, $E3, $00, $00]
	; OAM $05: [$00, $E3, $00, $00]
	; OAM $09: [$00, $E3, $00, $00]
	; OAM $0D: [$00, $E3, $00, $00]
	; OAM $11: [$00, $E3, $00, $00]
	; OAM $15: [$00, $E3, $00, $00]
	; OAM $19: [$80]($FF, $FF, $00) This is NOT in range, so the only byte processed here is $80. PPUOAMAddress+=4; PPUOAMAddress&=$FC; (PPUOAMAddress is now $1C)
	; OAM $1C: [$00, $E3, $00, $00]
	; OAM $20: [$00, $E3, $00, $00]
	; OAM $24: [$00, $E3, $00, $00]
	; This puts 9 objects in range of this scanline, so the sprite overflow flag is set!
	; (By the way, the sprites are only processed like this for a single scanline. The rest of the scanlines, PPUOAMAddress will be $00 going into sprite evaluation.)
	JSR TEST_MisalignedOAM_Evaluate ; Evaluate and increment error code.
	
	;;; Test 3 [Misaligned OAM Behavior]: Misaligned OAM "+5 behavior" Offset by 1 ;;;
	; If Secondary OAM is full, instead of incrementing the OAM Address by 4 and bitwise ANDing with $FC, you should instead only increment the OAM address by 5.
	; Before this test, let's clear page 2 (with $FFs).
	JSR ClearPage2
	; Copy data from a look up table to address $220
	LDX #0
TEST_MisalignedOAM_P5_Y_1_Loop:
	LDA MisalignedOAM_Y_LUT_Off1_Full,X
	STA $200, X
	INX
	CPX #43
	BNE TEST_MisalignedOAM_P5_Y_1_Loop
	JSR MisalignedOAM_Test		; Sync with (approximately) dot 0 of scanline 0.
	LDA #1			; The data we want to process in OAM first is at address 1.
	STA $2002		; Write this to $2002 to prime to PPU IO bus.
	LDX #$10		; We're going to write to $2003 with an offset, as a means to prevent the $2003 corruption.
	STA $20F3, X	; The dummy read prepared the CPU data bus with the value read from the PPU IO bus. Now the early write to $2003 will be #01, the same as the intended write.

	; Okay, so here's how these objects get processed.
	; OAM $01: [$00, $E3, $00, $00]
	; OAM $05: [$00, $E3, $00, $00]
	; OAM $09: [$00, $E3, $00, $00]
	; OAM $0D: [$00, $E3, $00, $00]
	; OAM $11: [$00, $E3, $00, $00]
	; OAM $15: [$00, $E3, $00, $00]
	; OAM $19: [$00, $E3, $00, $00]
	; OAM $1D: [$00, $E3, $00, $00]
	; OAM $21: [$80]($FF, $FF, $FF, $FF) This is NOT in range, so the only byte processed here is $80. Secondary OAM is full, so add 5. PPUOAMAddress+=5; (PPUOAMAddress is now $26)
	; OAM $26: [$00, $E3, $00, $00]
	; This puts 9 objects in range of this scanline, so the sprite overflow flag is set!
	; (By the way, the sprites are only processed like this for a single scanline. The rest of the scanlines, PPUOAMAddress will be $00 going into sprite evaluation.)
	JSR TEST_MisalignedOAM_Evaluate ; Evaluate and increment error code.
	
	;;; Test 4 [Misaligned OAM Behavior]: Misaligned OAM "+4* behavior" Offset by 1 (* Only +1 with the X Position) ;;;
	; In the "Arbitrary Sprite Zero" test, I said the following:
	;	- There's actually some wild stuff going on with the X position, but that's for a different test.
	; Now it's time to test for this!
	; When evaluating the X position of an object, it also makes the same "in range of scanline" calculation that the Y position makes.
	; It's a bit confusing to explain, so let me recap.
	; In the "Arbitrary Sprite Zero" test, I specifically stated:
	; 	- for odd ppu cycles: read index "PPUOAMAddress" of OAM. Let's call the value read "S"...
	;	- for even cycles: Evaluate "S"...
	;	- STEP 1: Check that the Y position of this object is in range of this scanline.
	;		- If the current scanline number-"S" is positive, and less than 8 (or 16 if the sprites are using the 8 by 16 mode) then this object is in range for this scanline.
	;	- STEP 2 to 4: Read "S" as the CHR data, attributes, and X position respectively. 
	;
	; The exact same calculation used in "STEP 1" to determine if a value is in range of the scanline happens again in STEP 4.
	; Except now "S" holds the value of the X position.
	; So, if the current scanline number-"S" is positive, and less than 8 (or 16 if the sprites are using the 8 by 16 mode) then this object is in range for this scanline.
	; In the case of the Y position not being in range, you would add 4 to PPUOAMAddress and bitwise AND PPUOAMAddress with $FC.
	; However, in the case of the X position not being in range, you only add 1 to PPUOAMAddress, though you still bitwise AND with $FC.
	; In aligned OAM, this bitwise AND is never noticed, as adding 1 will align the PPUOAMAddress.
	; With misaligned OAM, we can detect this, again, by putting 9 objects on a scanline.	
	
	JSR ClearPage2
	LDX #0
TEST_MisalignedOAM_P4_1_Loop:
	LDA MisalignedOAM_LUT_Off1,X
	STA $200, X
	INX
	CPX #41
	BNE TEST_MisalignedOAM_P4_1_Loop
	JSR MisalignedOAM_Test		; Sync with (approximately) dot 0 of scanline 0.
	LDA #1			; The data we want to process in OAM first is at address 1.
	STA $2002		; Write this to $2002 to prime to PPU IO bus.
	LDX #$10		; We're going to write to $2003 with an offset, as a means to prevent the $2003 corruption.
	STA $20F3, X	; The dummy read prepared the CPU data bus with the value read from the PPU IO bus. Now the early write to $2003 will be #01, the same as the intended write.
	; Okay, so here's how these objects get processed.

	; OAM $01: [$00, $E3, $00, $80]
	; OAM $05: [$00, $E3, $00, $00]
	; OAM $09: [$00, $E3, $00, $00]
	; OAM $0D: [$00, $E3, $00, $00]
	; OAM $11: [$00, $E3, $00, $00]
	; OAM $15: [$00, $E3, $00, $00]
	; OAM $19: [$00, $E3, $00, $80] This X value ($80, at OAM address $20) is NOT in range. PPUOAMAddress+=1; PPUOAMAddress&=$FC; (PPUOAMAddress is now $1C)
	; OAM $1C: [$80]($E3, $FF, $FF) This Y values is also not in range, so add 4 (and bitwise AND with $FC)
	; OAM $20: [$00, $E3, $00, $00]
	; OAM $24: [$00, $E3, $00, $00]

	; This puts 9 objects in range of this scanline, so the sprite overflow flag is set!
	; (By the way, the sprites are only processed like this for a single scanline. The rest of the scanlines, PPUOAMAddress will be $00 going into sprite evaluation.)
	JSR TEST_MisalignedOAM_Evaluate ; Evaluate and increment error code.

	;;; Test 5 [Misaligned OAM Behavior]: Misaligned OAM "+4* behavior" Offset by 1, Second OAM Full, so OAMAddr +=5 (* Only +1 with the X Position) ;;;
	; If Secondary OAM is full, instead of incrementing the OAM Address by 1 and bitwise ANDing with $FC, you should instead only increment the OAM address by 5.
	; OAM will be offset by 1.
	JSR ClearPage2
	LDX #0
TEST_MisalignedOAM_P4_1F_Loop:
	LDA MisalignedOAM_LUT_Off1_Full,X
	STA $200, X
	INX
	CPX #42
	BNE TEST_MisalignedOAM_P4_1F_Loop
	JSR MisalignedOAM_Test		; Sync with (approximately) dot 0 of scanline 0.
	LDA #1			; The data we want to process in OAM first is at address 1.
	STA $2002		; Write this to $2002 to prime to PPU IO bus.
	LDX #$10		; We're going to write to $2003 with an offset, as a means to prevent the $2003 corruption.
	STA $20F3, X	; The dummy read prepared the CPU data bus with the value read from the PPU IO bus. Now the early write to $2003 will be #01, the same as the intended write.
	; Okay, so here's how these objects get processed.
	; OAM $01: [$00, $E3, $00, $00]
	; OAM $05: [$00, $E3, $00, $00]
	; OAM $09: [$00, $E3, $00, $00]
	; OAM $0D: [$00, $E3, $00, $00]
	; OAM $11: [$00, $E3, $00, $00]
	; OAM $15: [$00, $E3, $00, $00]
	; OAM $19: [$00, $E3, $00, $00]
	; OAM $1D: [$00, $E3, $00, $80] This X value ($80, at OAM address $20) is NOT in range. PPUOAMAddress+=1; PPUOAMAddress&=$FC; (PPUOAMAddress is now $20)
	; OAM $20: [$80]($E3, $FF, $FF, $FF) This Y values is also not in range and secondary OAM is full, so add 5 (PPUOAMAddress is now $25)
	; OAM $25: [$00, $E3, $00, $80]
	; This puts 9 objects in range of this scanline, so the sprite overflow flag is set!
	; (By the way, the sprites are only processed like this for a single scanline. The rest of the scanlines, PPUOAMAddress will be $00 going into sprite evaluation.)
	JSR TEST_MisalignedOAM_Evaluate ; Evaluate and increment error code.

	;;; Test 6 [Misaligned OAM Behavior]: Misaligned OAM "+4* behavior" Offset by 2 (* Only +1 with the X Position) ;;;
	; OAM will be offset by 2.
	JSR ClearPage2
	LDX #0
TEST_MisalignedOAM_P4_2_Loop:
	LDA MisalignedOAM_LUT_Off2,X
	STA $200, X
	INX
	CPX #39
	BNE TEST_MisalignedOAM_P4_2_Loop
	LDX #0
	LDY #$1E
	JSR MisalignedOAM_Test		; Sync with (approximately) dot 0 of scanline 0.
	LDA #2			; The data we want to process in OAM first is at address 2.
	STA $2002		; Write this to $2002 to prime to PPU IO bus.
	LDX #$10		; We're going to write to $2003 with an offset, as a means to prevent the $2003 corruption.
	STA $20F3, X	; The dummy read prepared the CPU data bus with the value read from the PPU IO bus. Now the early write to $2003 will be #01, the same as the intended write.
	; Okay, so here's how these objects get processed.
	; OAM $02: [$00, $E3, $10, $00]
	; OAM $06: [$00, $E3, $20, $00]
	; OAM $0A: [$00, $E3, $30, $00]
	; OAM $0E: [$00, $E3, $40, $00]
	; OAM $12: [$00, $E3, $50, $00]
	; OAM $16: [$00, $E3, $60, $00]
	; OAM $1A: [$00, $E3, $70, $00]
	; OAM $1E: [$00, $E3, $00, $80] This X value ($80, at OAM address $21) is NOT in range. PPUOAMAddress+=1; PPUOAMAddress&=$FC; (PPUOAMAddress is now $20)
	; OAM $20: [$00, $80, $00, $00] 
	; This puts 9 objects in range of this scanline, so the sprite overflow flag is set!
	; (By the way, the sprites are only processed like this for a single scanline. The rest of the scanlines, PPUOAMAddress will be $00 going into sprite evaluation.)
	JSR TEST_MisalignedOAM_Evaluate ; Evaluate and increment error code.

	;;; Test 7 [Misaligned OAM Behavior]: Misaligned OAM "+4* behavior" Offset by 3 (* Only +1 with the X Position) ;;;
	JSR ClearPage2
	LDX #0
TEST_MisalignedOAM_P4_3_Loop:
	LDA MisalignedOAM_LUT_Off3,X
	STA $200, X
	INX
	CPX #40
	BNE TEST_MisalignedOAM_P4_3_Loop
	LDX #0
	LDY #$1E
	JSR MisalignedOAM_Test		; Sync with (approximately) dot 0 of scanline 0.
	LDA #3			; The data we want to process in OAM first is at address 3.
	STA $2002		; Write this to $2002 to prime to PPU IO bus.
	LDX #$10		; We're going to write to $2003 with an offset, as a means to prevent the $2003 corruption.
	STA $20F3, X	; The dummy read prepared the CPU data bus with the value read from the PPU IO bus. Now the early write to $2003 will be #01, the same as the intended write.
	; Okay, so here's how these objects get processed.
	; OAM $03: [$00, $10, $00, $00]
	; OAM $07: [$00, $20, $00, $00]
	; OAM $0B: [$00, $30, $00, $00]
	; OAM $0F: [$00, $40, $00, $00]
	; OAM $13: [$00, $50, $00, $00]
	; OAM $17: [$00, $60, $00, $00]
	; OAM $1B: [$00, $70, $00, $00]
	; OAM $1F: [$00, $80, $00, $80] This X value ($80, at OAM address $21) is NOT in range. PPUOAMAddress+=1; PPUOAMAddress&=$FC; (PPUOAMAddress is now $20)
	; OAM $20: [$80]($00, $80, $FF, $FF) Secondary OAM is full, so instead of the PPUOAMAddress += 4, PPUOAMAddress &= $FC behavior, it's just the PPUOAMAddress +=5 behavior. (PPUOAMAddress is now $25)
	; OAM $25: [$00, $FF, $FF, $FF]
	; This puts 9 objects in range of this scanline, so the sprite overflow flag is set!
	JSR TEST_MisalignedOAM_Evaluate ; Evaluate and increment error code.
	
	;; END OF TEST ;;
	JSR ClearOverscanNametable
	JSR DisableRendering_S
	LDA #1
	RTS
;;;;;;;

	
MisalignedOAM_Y_LUT_Off1:
	; Misaligned +1, YPos not in range.
	.byte $FF
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $80, $FF, $FF      ; Y position is not in range of this scanline, so OAM will become re-aligned.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	
	; object 6 is processed as $80 (not in range)
	; object 7 is processed as $00, $E3, $00, $00
	; If this was aligned, it looks like this: (upwards of 8 in a single scanline)
	; $FF, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $80, $FF, $FF 
	; $00, $E3, $00, $00 
	; $00, $E3, $00, $00

	
MisalignedOAM_Y_LUT_Off1_Full:
	; Misaligned +1, YPos not in range. (OAM will be full before re-aligning, adding +5 due to a hardware error)
	.byte $FF
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $80, $FF, $FF, $FF, $FF; Y position is not in range of this scanline, so OAM+=5; (no bitwise stuff)
	.byte $00			     ; X position and Y position are both in range of this scanline.

	; object 8 is processed as $80 (not in range)
	; object 9 is processed as $00, $E3, $00, $00
	; If this was aligned, it looks like this: (upwards of 8 in a single scanline)
	; $FF, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $00, $E3, $00
	; $00, $80, $FF, $FF
	; $FF, $FF, $00
	
	
MisalignedOAM_LUT_Off1:
	; Misaligned +1
	.byte $FF
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $80 ; Y position is in range of this scanline, X position is not. (OAM++; OAM &= $FC) (That $80 is now the first byte processed for the next object)
	.byte $E3, $FF, $FF		 ; OAM is aligned again.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	; object 7 is processed as $80, $E3, $00, $00
	; object 8 is processed as $00, $E3, $00, $00
	; If this was aligned, it looks like this: (upwards of 8 in a single scanline)
	; $FF, $00, $E3, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $80, $E3, $FF, $FF
	; $00, $E3, $00, $00
	
MisalignedOAM_LUT_Off1_Full:
	; Misaligned +1 (OAM will be full before re-aligning, adding +5 due to a hardware error)
	.byte $FF
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $80 ; Y position is in range of this scanline, X position is not. (OAM++; OAM &= $FC) (That $80 is now the first byte processed for the next object)
	.byte $E3, $FF, $FF, $FF ; OAM is aligned, but since this object isn't in range, and 2nd OAM is full, due to a hardware bug OAM += 5.
	.byte $00, $E3, $00, $00 ; X position and Y position are both in range of this scanline.
	; object 7 is processed as $80, $E3, $FF, $FF, $FF (womp womp not in range. add 5 for some reason, ha!)
	; object 8 is processed as $00, $E3, $00, $FF
	; If this was aligned, it looks like this: (upwards of 8 in a single scanline)
	; $FF, $00, $E3, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $00, $E3, $00, $00
	; $80, $E3, $FF, $FF, $FF
	; $00, $E3, $00, $00
	
MisalignedOAM_LUT_Off2:
	; Misaligned +2
	.byte $FF, $FF
	.byte $00, $E3, $10, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $20, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $30, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $40, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $50, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $60, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $70, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $E3, $00, $80 ; Y position is in range of this scanline, X position is not. (OAM++; OAM &= $FC) (That second $00 is now the first byte processed for the next object)
	.byte $00	  			 ; OAM is aligned again.
	; object 8 is processed as $00, $00, $80, $00
	; If this was aligned, it looks like this: (upwards of 8 in a single scanline)
	; $FF, $FF, $00, $E3
	; $10, $00, $00, $E3
	; $20, $00, $00, $E3
	; $30, $00, $00, $E3
	; $40, $00, $00, $E3
	; $50, $00, $00, $E3
	; $60, $00, $00, $E3
	; $00, $00, $80, $00
	; $FF, $FF, $FF, $FF
	
MisalignedOAM_LUT_Off3:
	; Misaligned +3
	.byte $FF, $FF, $FF
	.byte $00, $10, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $20, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $30, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $40, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $50, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $60, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $70, $00, $00 ; X position and Y position are both in range of this scanline.
	.byte $00, $80, $00, $80 ; X position and Y position are both in range of this scanline.
	.byte $FF, $FF, $00
	; object 8 is processed as $80, $00, $80, $FF, $FF
	; object 9 is processed as $00, $FF, $FF, $FF
	; If this was aligned, it looks like this: (upwards of 8 in a single scanline)
	; $FF, $FF, $00, $E3
	; $00, $00, $00, $E3
	; $00, $00, $00, $E3
	; $00, $00, $00, $E3
	; $00, $00, $00, $E3
	; $00, $00, $00, $E3
	; $00, $00, $00, $E3
	; $00, $00, $00, $E3
	; $00, $80, $FF, $FF

Address2004_PreRevisionG:
	; Revision G PPUs added the ability to read from OAM DATA.
	; In order to prevent Pre-Revision-G PPUs from "failing" the test, we exit early.
	; However, we will write on screen that we didn't actually finish the test.
	LDA <RunningAllTests
	BNE Address2004_PreRevG_SkipMSG
	JSR Print_PreRevGBehavior
	JSR PrintTextCentered
	.word $2370
	.byte "    Missing reads from $2004.   ", $FF
Address2004_PreRevG_SkipMSG:
	LDA #$39 ; Success code "E", referring to a pre revision G ppu.
	RTS
;;;;;;;

FAIL_Address2004_PreRevG:
	JMP Address2004_PreRevisionG ; too far to branch.

FAIL_Address2004_Behavior:
	JSR WaitForVBlank
	JSR OAMDMAWithPage2
	JMP FAIL_Address2004

TEST_Address2004_Behavior:
	;;; Test 1 [Address $2004 behavior]: Writes to $2004 update OAM, and increment the OAM address by 1 ;;;
	JSR DisableRendering
	LDA #0
	STA <dontSetPointer
	JSR PrintCHR	; Put a white square at $2001 on the nametable.
	.word $2001
	.byte $FC, $FF	
	JSR ResetScrollAndWaitForVBlank
	JSR OAMDMAWithPage2 ; run the OAM DMA, overwriting the whole thing with $FF
	LDA #0
	LDY #$FC
	STA $2004	; write $00 to OAM $00
	STY $2004	; write $FC to OAM $01
	STA $2004	; write $00 to OAM $02
	LDA #8
	STA $2004	; write $08 to OAM $03
	; Due to how writing here increments the OAM address, the sprite zero hit won't occur during scanline 1. It will instead occur during scanline 2, but this test is just checking to see if it happens at all.
	JSR EnableRendering
	JSR Clockslide_3000 ; Wait long enough for the sprite zero hit to occur.
	LDA $2002
	AND #$40
	BEQ FAIL_Address2004_Behavior
	INC <ErrorCode
	
	;;; Test 2 [Address $2004 behavior]: Reads from $2004 give you a value in OAM, but do not increment the OAM address ;;;
	JSR ClearPage2
	LDA #$5A			; OAM address $00 will have the value $5A.
	STA $200			;
	LDA #$A5			; and OAM address $01 will have the value $A5.
	STA $201			;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; run the OAM DMA with page 2.
	STA $2002 ; Prep buffer to check for Pre-Revision-G behavior.
	LDA $2004
	CMP #2
	BEQ FAIL_Address2004_PreRevG	; Pre revision G behavior detected! Let's get out of here.
	CMP #$5A
	BNE FAIL_Address2004_PreRevG	; You should read the value $5A. (This doesn't use a buffer like reading $2007)
	LDA $2004
	CMP #$5A
	BNE FAIL_Address2004_Behavior	; The OAM Address didn't increment, so the value will still be $5A.
	INC <ErrorCode
	
	;;; Test 3 [Address $2004 behavior]: Reads from the attribute bytes are missing bits 2 through 5 ;;;
	; If OAM is misaligned, it wouldn't be the attribute bytes in that case.
	; Specifically, address n+2, where "n" is a multiple of 4, is missing bits.
	; So, address $02, $06, $0A, $0E, $12, $16... and so on.
	JSR ClearPage2
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; run the OAM DMA with page 2.
	; OAM should be all $FFs, except the attribute addresses, which should be $E3.
	STA $2004 ; INC OAM address to $01
	STA $2004 ; INC OAM address to $02
	LDA $2004
	CMP #$E3
	BNE FAIL_Address2004_Behavior1	; You should read the value $E8
	INC <ErrorCode
	
	;;; Test 4 [Address $2004 behavior]: Reads from $2004 during PPU cycle 1 to 64 of a visible scanline (with rendering enabled) will always read $FF ;;;
	JSR ClearPage2
	LDA #$5A			; OAM address $00 will have the value $5A.
	STA $200			;
	LDA #$A5			; and OAM address $01 will have the value $A5.
	STA $201			;
	JSR WaitForVBlank
	JSR DisableRendering
	LDX #0
	LDA #0
	JSR VblSync_Plus_A
	; Sync to dot 0 of VBlank
	LDA #02
	STA $4014
	JSR EnableRendering
	JSR ClockslideFromWord
	.word 1834
	LDA $2004	; +9 cycles before the read.
	CMP #$FF
	BNE FAIL_Address2004_Behavior1	; Despite OAM Address $00 being $5A, the PPU is busy clearing Secondary-OAM to $FF, so this will read $FF.
	INC <ErrorCode
	
	;;; Test 5 [Address $2004 behavior]: Reads from $2004 during PPU cycle 1 to 64 of a visible scanline (with rendering disabled) does a regular read of $2004 ;;;
	JSR WaitForVBlank
	JSR DisableRendering
	LDA #0
	JSR VblSync_Plus_A
	; Sync to dot 0 of VBlank
	LDA #02
	STA $4014
	JSR DisableRendering
	JSR ClockslideFromWord
	.word 1834
	LDA $2004	; +9 cycles before the read.
	CMP #$5A
	BNE FAIL_Address2004_Behavior1	; Despite being between cycle 1 and 64 of a visible scanline, since rendering is disabled, it reads $5A.
	INC <ErrorCode
	BNE TEST_Address2004_Behavior_Continue ; branch always around the fail case.
	
FAIL_Address2004_Behavior1:
	JMP FAIL_Address2004

TEST_Address2004_Behavior_Continue:
	;;; Test 6 [Address $2004 behavior]: Writing to $2004 on a visible scanline increments the OAM address by 4 ;;;
	LDA #$8C
	STA $204
	JSR WaitForVBlank
	JSR DisableRendering
	LDA #0
	JSR VblSync_Plus_A
	; Sync to dot 0 of VBlank
	LDA #02
	STA $4014
	JSR EnableRendering
	JSR ClockslideFromWord
	.word 1822
	LDA <$00	;+9	(This was originally a NOP, +6 cycles, but if your $2004 instruction doesn't have a delay of a few PPU cycles, then you would fail this test here, and that's not what this test is testing for.)
	LDA #0		;+6
	STA $2004	;+9 before write (+3 after). write with 20 ppu cycles until dot 0. (the CPU write occurs on dot 321 of the pre-render line)
	STA $2001   ;+9 before write, disable rendering with 8 ppu cycles before dot 0.
	LDA $2004
	CMP #$8C
	BNE FAIL_Address2004_Behavior1	; Despite being between cycle 1 and 64 of a visible scanline, since rendering is disabled, it reads $5A.
	INC <ErrorCode

	;;; Test 7 [Address $2004 behavior]: Writing to $2004 on a visible scanline doesn't write to OAM ;;;
	; leeching off the results of the previous test...
	; PPUOAMAddress is currently 4
	LDX #4
TEST_Address2004_Behavior_Loop:
	STA $2004	; A = $8C, so we're overwriting all of OAM with $8C right now.
	INX
	BNE TEST_Address2004_Behavior_Loop
	; OAM Address is now 0.
	; If writing during rendering wrote a value, this address would be $00. Instead, it should be $5A.
	LDA $2004
	CMP #$5A
	BNE FAIL_Address2004_Behavior1
	INC <ErrorCode

	;;; Test 8 [Address $2004 behavior]: Reads from $2004 during PPU cycle 65 to 256 of a visible scanline (with rendering enabled) reads from the current OAM address, which is changing every other ppu cycle.;;;
	JSR WaitForVBlank
	JSR DisableRendering
TEST_Address2004_Behavior_loop:			; Set up page 2 so every value is essentially the index into OAM
	TXA									; (As mentioned in test 3, the attribute bytes will be missing a few bits, but that's fine.)
	STA $200, X							; We're going to read from OAM in the middle of evaluation to see where the OAM address is.
	INX									;
	BNE TEST_Address2004_Behavior_loop	;
	LDA #0
	JSR VblSync_Plus_A
	; Sync to dot 0 of VBlank
	LDA #02
	STA $4014
	JSR EnableRendering
	; Let's aim for about dot 130 of scanline 0.
	JSR ClockslideFromWord
	.word 1876
	LDA $2004
	BEQ FAIL_Address2004_Behavior1	; It definitely shouldn't be $00.
	CMP #$FF
	BEQ FAIL_Address2004_Behavior1	; Since it's inconsistent between CPU/PPU clock alignments, (and probably different on different console revisions) we'll simply just check that it isn't FF.
	INC <ErrorCode

	;;; Test 9 [Address $2004 behavior]: Reads from $2004 during PPU cycle 256 to 320 of a visible scanline (with rendering enabled) reads $FF again. ;;;
	JSR WaitForVBlank
	JSR DisableRendering

	LDA #0
	JSR VblSync_Plus_A
	; Sync to dot 0 of VBlank
	LDA #02
	STA $4014
	JSR EnableRendering
	; Let's aim for about dot 310 of scanline 0.
	JSR ClockslideFromWord
	.word 1936
	LDA $2004
	CMP #$FF
	BNE FAIL_Address2004_Behavior2	; This reads $FF. (I'll need to look into why, but I know this is the case.)
	INC <ErrorCode
	
	;;; Test A [Address $2004 behavior]: Writing to $2004 on a visible scanline increments the OAM address by 4, and bitwise AND the OAM Address with $FC ;;;
	LDA #$8C
	STA $204
	JSR WaitForVBlank
	JSR DisableRendering
	LDA #0
	JSR VblSync_Plus_A
	; Sync to dot 0 of VBlank
	LDA #$02
	STA $4014
	JSR EnableRendering
	JSR ClockslideFromWord
	.word 1822
	LDX #5
	LDA #1
	STA $2006, X ; PPU OAM is 1.	
	LDA #0		;+6
	STA $2004	;+9 before write (+3 after). write with 20 ppu cycles until dot 0. (the CPU write occurs on dot 321 of the pre-render line)
	STA $2001   ;+9 before write, disable rendering with 8 ppu cycles before dot 0.
	LDA $2004
	CMP #$8C
	BNE FAIL_Address2004_Behavior2	; Despite being between cycle 1 and 64 of a visible scanline, since rendering is disabled, it reads $5A.

	;; END OF TEST ;;
	JSR ClearOverscanNametable
	JSR WaitForVBlank
	JSR DisableRendering_S
	LDA #$41 ; Success code "G", referring to revision G PPU (or later) behavior.
	RTS
;;;;;;;

	
FAIL_Address2004_Behavior2:
	JMP FAIL_Address2004

FAIL_APURegActivation_RevE:
	JMP Stress2004_RevE

FAIL_APURegActivation_Pre:
	LDA #1
	STA <ErrorCode
	JMP TEST_Fail

TEST_APURegActivation:
	;;; Test 1 [APU Register Activation]: Pre-requisite test suite: Does DMA affect the data bus? Is DMC DMA timing accurate? Is open bus accurate enough for this test? How about PPU IO Bus? What about the PPU Read buffer? OAM DATA? ;;;
	; For the purposes of debugging, you can press select to show the debug menu. Address $50 will be labeled 00 to 05 based on which pre-requisite it fails.

	LDA <result_DMCDMASync_PreTest	; This is written before the main menu loads when resetting the ROM. If you aren't passing this test (and using save-states), you'll need to reboot the ROM to update this value.
	CMP #1
	BNE FAIL_APURegActivation_Pre ; Fail if the DMC DMA doesn't update the data bus.
	INC <$50 ; for debugging.
	
	JSR TEST_DMA_Plus_2007R
	CMP #1
	BNE FAIL_APURegActivation_Pre ; Fail if DMC DMA timing is off.
	INC <$50 ; for debugging.


	JSR DisableRendering ; This is mostly used to make sure OAM Corruption doesn't conflict with the OAMDATA pre-test.
	LDY #$10	 ; A copy of Open Bus test 3. If this fails, then open bus isn't reliable enough for this test.
	LDA $50F8, Y ; This offset changes the high byte of the value read, but not the data bus.
	CMP #$50
	BNE FAIL_APURegActivation_Pre ; Fail if open bus is faked.
	INC <$50 ; for debugging.

	LDA #$5A
	STA $2002
	LDA #0
	LDA $3000 ; use a mirror to test for mirrors too.
	CMP #$5A
	BNE FAIL_APURegActivation_Pre ; Fail if PPU IO open bus doesn't exist.
	INC <$50 ; for debugging.

	JSR WriteToPPUADDRWithByte
	.byte $2C, $00
	.byte $A5, $FF
	JSR ReadPPUADDRFromWord
	.byte $2C, $00
	CMP #$A5
	BNE FAIL_APURegActivation_Pre ; Fail if the PPU read buffer isn't working.
	INC <$50 ; for debugging.

	LDX #0 ; Check 
	STX $2003
	LDA #$5A
	STA $2004
	TXA
	LDX #1
	STA $2002
	STA $2002, X ; safely write to $2003 without the risk of OAM Corruption.
	LDA #$A5
	STA $2002
	TXA
	LDA $2004 ; Read from OAMDATA
	CMP #$A5 ; Pre-revision-G PPU behavior!
	BEQ FAIL_APURegActivation_RevE
	CMP #$5A
	BNE FAIL_APURegActivation_Pre

	JSR ResetScrollAndWaitForVBlank
	LDA #02
	STA <ErrorCode
	; It is assumed we're not going to crash when running this test if those 2 pre-requisites pass.

	;;; Test 2 [APU Register Activation]: Controller ports only have bit 0 and open bus. And maybe the Famicom microphone. ;;;
	; Confirm there's nothing odd going on with the controller ports.
	LDA $4016
	AND #$BA
	BNE FAIL_APURegActivation0
	LDA $4017
	AND #$BE
	BNE FAIL_APURegActivation0
	INC <ErrorCode

	;;; Test 3 [APU Register Activation]: Pre-requisite test: Reading from $4015 clears the "frame interrupt flag" ;;;
	SEI ; If the frame interrupt flag is set without this, we can get stuck in an infinite loop of BRK instructions.
	LDA #0
	STA $4017	; enable the frame counter Interrupt flag.
	JSR ClockslideFromWord
	.word 29880 ; wait for the frame interrupt flag.
	LDA $4015
	AND #$40
FAIL_APURegActivation_slide:
	BEQ FAIL_APURegActivation0 ; If this fails, the Frame interrupt flag wasn't set? Likely not implemented.
	LDA $4015
	AND #$40
	BNE FAIL_APURegActivation0 ; If this fails, the Frame interrupt flag wasn't cleared when read last time.
	INC <ErrorCode
	BNE APURegActivation_Continue
	
FAIL_APURegActivation0:
	JMP FAIL_APURegActivation
	
APURegActivation_Continue:
	;;; Test 4 [APU Register Activation]: Can the DMA read from the APU registers when the CPU is not executing out of page $40? ;;;	
	; What's happening here?
	; The 2A03 chip (the CPU/APU) has an address bus.
	; Inside the 2A03 chip are 3 address buses: The 6502 Address Bus, the DMC Address Bus, and the OAM Address bus. On any given cycle, only one of these buses can be chosen to connect to the 2A03 address bus.
	; Here's the catch. Reading from the APU registers requires the 6502 address bus to be in the range of $4000 through $401F.
	; If the OAM address bus is pointing to $4000 through $401F, and the 6502 address bus isn't, then the OAM DMA will only read open bus from that range.
	; Which can be detected, since reading $4015 clears the interrupt flag.
	;
	; This test will write $40 to $4014, running an OAM DMA that will read from address $4000 to $40FF.
	; However, the APU registers are not active! So every value read by the DMA will be open bus.
	JSR ClockslideFromWord
	.word 29880 ; wait for the frame interrupt flag
	LDA #$40
	STA $4014	; OAM DMA with page $40.
	; This does *NOT* read from the APU Registers!
	LDA $4015
	AND #$40
	BEQ FAIL_APURegActivation_slide ; If this fails, the DMA read from the APU registers.
	INC <ErrorCode

	;;; Test 5 [APU Register Activation]: Can your emulator handle the wacky setup required to determine if the APU registers are active due to the 6502 address bus? (this could cause a crash) ;;;
	; Oh- also don't press anything on controller 2 during this test. thanks. :)
	;
	; Okay, so what is this test all about?
	; The APU registers (from $4000 to $4017) are not always accessible.
	; For instance, in the previous test, the APU registers were not active, so that OAM DMA didn't read any of the values there.
	; So "What activates the APU registers?" I hear you asking.
	; These registers are active when the 6502 Address Bus is in the range $4000 through $401F.
	; So if the 6502 address bus was within that range, and a OAM DMA were to occur, then the OAM DMA would be able to read the APU registers.
	;
	; Here's the plan. (Special thanks to lidnariq and Fiskbit)
	; Execute STA $4014 (A = $40) from address $3FFE. (The 6502 address bus will be $4001 when the OAM DMA occurs. Follow that up with a BRK from address $4001.)
	; In order to make this work, we need the PPU IO bus to be $8D, the PPU Buffer to be $14, and Open Bus to be $40
	; So, the order of operations here is: 
	; Prepare PPU buffer with $14. (some writes to $2006, a write to $2007, more writes to $2006, and a read from $2007)
	; Prepare PPU IO bus with $8D. Write $8D to $2002.
	; Now, when we execute this:
	; [$3FFE = $8D] [$3FFF = $14] [DMC DMA! Overwrite data bus with $40] [$4000 = $40] [OAM DMA!]
	; Which will result in an OAM DMA where the 6502 Data bus is in-fact from the range $4000 to $401F, so the OAM DMA *will* read from all the registers.
	; And then the final value of the data bus will be $00, so the following instruction will be BRK.
	;
	; We'll also want to set up one of the audio channels to be playing, so the results are slightly more interesting. (so APU STATUS has a value other than $00) How about the triangle channel?
	;
	; Okay, but what's actually happening during the DMA? 
	;
	; The only registers at play here are $4015, $4016, and $4017, since those are the only readable APU registers.
	; However, since the APU registers are active (the 6502 address bus is within $4000 through $401F) the OAM DMA can read from the APU registers.
	; Surprisingly, these registers have mirrors every $20 bytes. They just aren't normally accessible, as the 6502 address bus would typically be out of the $4000 through $401F range when trying to read these mirrors.
	; However, with the APU registers active, the OAM DMA will be able to read from the APU registers and their mirrors.
	; Here's the values that are expected to be put in OAM by this DMA.
	;
	;      00 01 02 03 04 05 06 07 08 09 0A 0B 0C 0D 0E 0F
	;    ┌─────────────────────────────────────────────────┐
	; 00 │ 50 50 40 50 50 50 40 50 50 50 40 50 50 50 40 50 │ ; The value of $50 is left over from the data bus. The attribute bytes from OAM are missing bit 4 though, so they are read back as $40.
	; 10 │ 50 50 40 50 50 44 41 40 40 40 40 40 40 40 40 40 │ ; The $40's are the left over data bus. The value of $44 is the frame interrupt flag + the triangle channel from reading address $4015 (APU Status).
	; 20 │ 40 40 40 40 40 40 40 40 40 40 40 40 40 40 40 40 │ ; Referring to the above line, the $41 is open bus + reading controller 1, and $40 is open bus + controller 2. (this line is just open bus)
	; 30 │ 40 40 40 40 40 04 01 00 00 00 00 00 00 00 00 00 │ ; This time, the frame interrupt flag is cleared, which clears bit 6 of open bus in future reads. The $01 is just controller 1. Controller 2 is still $00.
	; 40 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │ ; All zeroes. Just open bus.
	; 50 │ 00 00 00 00 00 04 01 00 00 00 00 00 00 00 00 00 │ ; Just the triangle playing with APU STATUS, and controller 1 being $01, which will never change. Controller 2 is still $00, and will never change.
	; 60 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │
	; 70 │ 00 00 00 00 00 04 01 00 00 00 00 00 00 00 00 00 │ ; Actually a correction about controller 2. If your DMA somehow reads the controller port extra times, this will eventually be $01, as will every open bus byte following it.
	; 80 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │ ; If that does occur, you likely won't execute a BRK instruction on address $4001. It would likely be ORA <$01, X, which I could use to manipulate the data bus into an RTS!
	; 90 │ 00 00 00 00 00 04 01 00 00 00 00 00 00 00 00 00 │
	; A0 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │
	; B0 │ 00 00 00 00 00 04 01 00 00 00 00 00 00 00 00 00 │
	; C0 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │
	; D0 │ 00 00 00 00 00 04 01 00 00 00 00 00 00 00 00 00 │
	; E0 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │
	; F0 │ 00 00 00 00 00 04 01 00 00 00 00 00 00 00 00 00 │
	;    └─────────────────────────────────────────────────┘

	; Step 1: Set up the IRQ function
	LDA #$68	;PLA
	STA $600	; - PLA (Flags from BRK)
	STA $601	; - PLA (Return address Low)
	STA $602	; - PLA (Return Address High)
	LDA #$A9	; LDA #Immediate
	STA $603	; - LDA
	STA $604	; - #$A9
	LDA #$60	;RTS
	STA $605	; - RTS (to the JSR inside this test.)
	; Step 2: Begin playing the triangle channel. (so APU Status isn't $00)
	LDA #4
	STA $4015	; enable the triangle channel
	LDA #$F0
	STA $400B
	LDA #$FF
	STA $4008
	; Step 3: strobe controllers and read controller 1 eight times.
	JSR ReadController1
	; Controller 2 was also strobed, but never read.
	; Step 4: Put $14 in the PPU read buffer.
	JSR WaitForVBlank
	JSR WriteToPPUADDRWithByte
	.byte $2C, $00
	.byte $14, $FF
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDA $2007 ; Prep the buffer with the value of $14 written to PPU $2400
	JSR ResetScroll
	; Step 5: Put $8D in the PPU IO bus.
	LDA #$8D
	STA $2002
	; Step 6: Try and prevent a crash with incorrect results of the test.
	LDX #0 	 ; If (instead of BRK) you run: ORA <$01, X...
	LDA #$60 ; This value of $60 will be put on the data bus. an RTS instruction!
	STA <$01 ; And since the BRK jumps to a function loading the value of A with $A9, we can check for this after the test.
		
	; Step 7: Schedule a DMA
	JSR DMASyncWith40
	; We have 50 CPU cycles until the DMA occurs.
	LDA #$50
	; This LDA took 2 cycles, and JSR takes 6 cycles, so we want the DMA to occur 3 cycles after that. We need to stall for 39 CPU cycles
	JSR Clockslide_39	; This takes 39 CPU cycles
	JSR $3FFE	; Jump to $3FFE, as explained above.
	; Making it back here is honestly an accomplishment. This should not crash, but I can't really prepare for incorrect emulation any more than I did in the above tests.
	; If the wrong value remains on the data bus, then there's not much I can do about that. Hope you execute a BRK?
	; And hey, if you didn't, I sure hope you executed an RTS. Speaking of, let's check for that magic number set by the LDA inside the BRK routine.
	CMP #$A9
	BNE FAIL_APURegActivation
	INC <ErrorCode
	
	;;; Test 6 [APU Register Activation]: The DMA can read from the APU registers when the CPU is executing out of page $40? ;;;
	; Step 1: copy OAM to page 2.
	JSR CopyOAMToPage5
	; Instead of making a 256 byte large look up table, I'm going to check each row individually. The result should match that table printed out above in the Test 4 description.
	; X already equals zero.
	LDY #0
TEST_APURegActivation_Eval_0:		;
	LDA $500,X						; Read the value copied from OAM
	CMP TEST_APURegActivation_E0Key, Y; This row should be a pattern of 50 50 40 50
	BNE FAIL_APURegActivation		; If it's not a match, you fail
	INY								; INY for the key here.
	TYA								; clamp Y to 0 through 3
	AND #3							; ^
	TAY								; ^
	INX								; If it IS a match, check the next one.
	CPX #$15						; Loop this through address $214
	BNE TEST_APURegActivation_Eval_0;
	LDA $500,X						; Read the value copied from OAM at $215
	CMP #$44						; This should be 44
	BNE FAIL_APURegActivation		; If it's not $44, you fail
	INX								; Increment X for the next one.
	LDA $500,X						; Read the value copied from OAM at $216
	AND #$FB						; Mask away the famicom's microphone bit.
	CMP #$41						; This should be 41
	BNE FAIL_APURegActivation		; If it's not $41, you fail
	INX								; Increment X for the next one.
TEST_APURegActivation_Eval_1:		;
	LDA $500,X						; Read the value copied from OAM
	CMP #$40						; This row should be all $40's
	BNE FAIL_APURegActivation		; If it's not $40, you fail
	INX								; If it IS $40, check the next one.
	CPX #$35						; Loop this through address $234
	BNE TEST_APURegActivation_Eval_1;
	; From here on out, it's a pattern of $04, $01, and $00 repeated $1E times
	LDY #0
TEST_APURegActivation_Eval_2:
	CPY #2
	BPL TEST_APURegActivation_Skip0401
	LDA $500,X						; Read the value copied from OAM at $2_5
	CMP #$04						; This should be 04
	BNE FAIL_APURegActivation		; If it's not $04, you fail
	INX								; Increment X for the next one.
	LDA $500,X						; Read the value copied from OAM at $2_6
	AND #$FB						; Mask away the famicom's microphone bit.
	CMP #$01						; This should be 01
	BNE FAIL_APURegActivation		; If it's not $01, you fail
	INX								; Increment X for the next one.	
	LDY #02							; It probably should have been INY's for neatness, but this saves 2 CPU cycles.
TEST_APURegActivation_Skip0401:
	LDA $500,X						; Read the value copied from OAM
	BNE FAIL_APURegActivation		; If it's not $00, you fail
	INY								; Increment Y for the next one.
	CPY #$20
	BNE TEST_APURegActivation_SkipResetY	; if Y=20, reset to 0, so we can check for the "$04 $01"
	LDY #0
TEST_APURegActivation_SkipResetY:
	INX								; Increment X for the next one.	
	BNE TEST_APURegActivation_Eval_2
	; Bravo!
	INC <ErrorCode
	BNE TEST_APURegActivation_Continue

FAIL_APURegActivation:
	LDA #$40
	STA $4017
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_APURegActivation_E0Key:
	.byte $50, $50, $40, $50


TEST_APURegActivation_Continue:
	;;; Test 7 [APU Register Activation]: If the APU registers are active, there will be bus conflicts if the OAM DMA is reading from outside of open bus. ;;;
	; The setup here is incredibly similar, except the OAM DMA will occur on page 2 instead, after clearing page 2 to be 50% FFs and 50% 00s.
	;
	; Here's how OAM should end up after this test:
	;
	;      00 01 02 03 04 05 06 07 08 09 0A 0B 0C 0D 0E 0F
	;    ┌─────────────────────────────────────────────────┐
	; 00 │ FF FF E3 FF FF FF E3 FF FF FF E3 FF FF FF E3 FF │ ; The value of $FF is because we cleared page 2 with a bunch of FFs. (and the $E3 is the attribute bytes)
	; 10 │ FF FF E3 FF FF 24 E3 FF FF FF E3 FF FF FF E3 FF │ ; The value of $24 is the triangle channel from reading address $4015, + bit 5 is set from the byte on page 2.
	; 20 │ FF FF E3 FF FF FF E3 FF FF FF E3 FF FF FF E3 FF │ ; Amusingly, it does not appear to have read the controllers, despite the reads from APU_STATUS.
	; 30 │ FF FF E3 FF FF 24 E3 FF FF FF E3 FF FF FF E3 FF │
	; 40 │ FF FF E3 FF FF FF E3 FF FF FF E3 FF FF FF E3 FF │
	; 50 │ FF FF E3 FF FF 24 E3 FF FF FF E3 FF FF FF E3 FF │
	; 60 │ FF FF E3 FF FF FF E3 FF FF FF E3 FF FF FF E3 FF │
	; 70 │ FF FF E3 FF FF 24 E3 FF FF FF E3 FF FF FF E3 FF │
	; 80 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │ ; I made the second half of page 2 all zeroes.
	; 90 │ 00 00 00 00 00 04 00 00 00 00 00 00 00 00 00 00 │
	; A0 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │
	; B0 │ 00 00 00 00 00 04 00 00 00 00 00 00 00 00 00 00 │
	; C0 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │
	; D0 │ 00 00 00 00 00 04 00 00 00 00 00 00 00 00 00 00 │
	; E0 │ 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 │
	; F0 │ 00 00 00 00 00 04 00 00 00 00 00 00 00 00 00 00 │ 
	;    └─────────────────────────────────────────────────┘
	;
	; Most amusingly, it looks like $4015 is read, but $4016 and $4017 aren't visible in this chart. (But don't let that fool you, as the controllers are still getting clocked... on some consoles.)
	
	JSR ClearPage2 ; This sets address $200 through $2FF to the value #$FF.
	LDX #$80
	LDA #0
TEST_APURegActivation_Prep6Loop: ; And this loop makes address $280 through $2FF the value #$00
	STA $200, X
	INX 
	BNE TEST_APURegActivation_Prep6Loop
	LDA #$40
	STA $4017
	
	; Run the same setup as the above test.
	LDA #4
	STA $4015	; enable the triangle channel
	LDA #$F0
	STA $400B
	LDA #$FF
	STA $4008
	; strobe controllers.
	LDA #1
	STA $4016
	LSR A
	STA $4016
	; Put $14 in the PPU read buffer.
	JSR WaitForVBlank
	JSR DisableRendering
	JSR WriteToPPUADDRWithByte
	.byte $2C, $00
	.byte $14, $FF
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDA $2007 ; Prep the buffer with the value of $14 written to PPU $2400
	JSR ResetScroll
	; Put $8D in the PPU IO bus.
	LDA #$8D
	STA $2002	
	; Schedule a DMA
	JSR DMASyncWith40
	; We have 50 CPU cycles until the DMA occurs.
	LDA #$02
	; That LDS took 2 cycles, and JSR takes 6 cycles, so we want the DMA to occur 3 cycles after that. We need to stall for 41 CPU cycles
	JSR Clockslide_39	; This takes 41 CPU cycles
	JSR $3FFE	; Jump to $3FFE, as explained above.
	;;;;;; A real big loop to read compare the values in OAM with the desired results.
	LDX #0
	JSR CopyOAMToPage5
	
	LDY #$0B	; Y loops back to $00 in $15 bytes
TEST_APURegActivation_Eval_3:
	CPY #2
	BPL TEST_APURegActivation_Skip0601
	LDA $500,X						; Read the value copied from OAM at $2_5
	CMP #$24						; This should be 24
	BNE FAIL_APURegActivation2		; If it's not $24, you fail
	INX								; Increment X for the next one.
	LDA $500,X						; Read the value copied from OAM at $2_6
	CMP #$E3						; This should be E3
	BEQ TEST_APURegActivation_Eval_3p6; If it's not $E3, check $E0
	CMP #$E0
	BEQ TEST_APURegActivation_Eval_3p6; If it's not $E0, you fail
	CMP #$E1 						; And also check for $E1, which happens if you are holding A.
	BNE FAIL_APURegActivation2		; If it's not $E0, you fail
TEST_APURegActivation_Eval_3p6:
	INX								; Increment X for the next one.	
	LDA $500,X						; Read the value copied from OAM at $2_7
	CMP #$FF						; This should be FF
	BEQ TEST_APURegActivation_Eval_3p7; If it's not $FF, check $E0
	CMP #$E0						; This should be $FF (or $E0)
	BNE FAIL_APURegActivation2		; If it's not $FF, check $E0
	TEST_APURegActivation_Eval_3p7:
	INX								; Increment X for the next one.	
	LDY #03							; It probably should have been INY's for neatness, but this saves 2 CPU cycles.
TEST_APURegActivation_Skip0601:
	LDA $500,X						; Read the value copied from OAM
	PHA
	TXA
	AND #3
	CMP #02
	BNE TEST_APURegActivation_CheckForFFInsteadOfE7
	PLA
	CMP #$E3
	BNE FAIL_APURegActivation2
	BEQ TEST_APURegActivation_EvalCont
TEST_APURegActivation_CheckForFFInsteadOfE7:
	PLA
	CMP #$FF
	BNE FAIL_APURegActivation2		; If it's not $FF, you fail
TEST_APURegActivation_EvalCont:
	INY								; Increment Y for the next one.
	CPY #$20
	BNE TEST_APURegActivation_YSkip2	; if Y=20, reset to 0, so we can check for the "$04 $01"
	LDY #0
TEST_APURegActivation_YSkip2:
	INX								; Increment X for the next one.	
	CPX #$80
	BNE TEST_APURegActivation_Eval_3
TEST_APURegActivation_Eval_4:
	CPY #2
	BPL TEST_APURegActivation_Skip0602
	LDA $500,X						; Read the value copied from OAM at $2_5
	CMP #$04						; This should be 04
	BNE FAIL_APURegActivation2		; If it's not $04, you fail
	INX								; Increment X for the next one.
	LDA $500,X						; Read the value copied from OAM at $2_6
	BNE FAIL_APURegActivation2		; If it's not $00, you fail
	INX								; Increment X for the next one.	
	LDA $500,X						; Read the value copied from OAM at $2_7
	BNE FAIL_APURegActivation2		; If it's not $00, you fail
	INX								; Increment X for the next one.	
	LDY #03							; It probably should have been INY's for neatness, but this saves 2 CPU cycles.
TEST_APURegActivation_Skip0602:
	LDA $200,X						; Read the value copied from OAM
	BNE FAIL_APURegActivation2; If it's not $00, you fail
	INY								; Increment Y for the next one.
	CPY #$20
	BNE TEST_APURegActivation_YSkip3	; if Y=20, reset to 0, so we can check for the "$04 $01"
	LDY #0
TEST_APURegActivation_YSkip3:
	INX								; Increment X for the next one.	
	BNE TEST_APURegActivation_Eval_4
	INC <ErrorCode
	
	JMP TEST_APURegActivation_Finale ; I moved this part because it contains a lot of bytes, and ruined a bunch of branches.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

FAIL_APURegActivation2:
	LDA #$40
	STA $4017
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

FAIL_DMA_Timing:
	LDA #$40
	STA $4017
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_DMA_Plus_4015R:
	;;; Test 1 [DMA + $4015 Read]: Does the frame interrupt flag ever get set? ;;;
	SEI
	LDA #$00
	STA $4017
	JSR ClockslideFromWord
	.word 29880
	BIT $4015	; If the frame interrupt flag is set, bit 6 will be set. (set the overflow flag)
	BVC FAIL_DMA_Timing
	INC <ErrorCode

	;;; Test 2 [DMA + $4015 Read]: Does the DMA happen at the right time? ;;;
	JSR DMASync_50CyclesRemaining
	LDA #$4F			;2
	STA $4010			;4
	LDA #$00			;2
	STA $4017			;4
	JSR Clockslide_29780;29780
	JSR Clockslide_200	;100

	; so far, we've ran 29892 cycles since leaving our "DMA Sync in 50 CPU cycles." subroutine.
	; Luckily, I set the DMA to loop every 432 CPU cycles.
	JSR Clockslide_16
	BIT $4015	; If the frame interrupt flag is set, bit 6 will be set. (set the overflow flag) However, we time this DMA to also read this address, clearing the bit. (the overflow flag should be cleared after this BIT instruction)
	BVS FAIL_DMA_Timing	
	
	;; END OF TEST ;;
	LDA #$40
	STA $4017
	LDA #1
	RTS
;;;;;;;

TEST_DMA_Plus_4016R:
	;;; Test 1 [DMA + $4016 Read]: Does the DMA Update the read-sensitive controller port? (also doubles as a test for DMA timing) ;;;
	
	JSR DMASync_50CyclesRemaining
	JSR Clockslide_35
	LDA #1		; -2 = 48
	STA $4016	; -4 = 44
	LDA #0		; -2 = 42
	STA $4016	; -4 = 38
	LDA $4016 	; -3 = 35
	LSR A
	ROL <$50
	LDX #7	; read from the controller port 7 more times.
TEST_DMA_Plus_4016R_Loop:
	LDA $4016
	LSR A
	ROL <$50
	DEX
	BNE TEST_DMA_Plus_4016R_Loop
	; read the controller again for a "control group" (the player might still be holding A, or for some other reason, other buttons.
	JSR ReadController1
	LDA <controller
	ASL A
	STA <$51
	ORA #1
	CMP <$50
	BNE DMA_Plus_4016R_TryFamicomControllerBehavior

	;; END OF TEST ;;
	LDA <RunningAllTests
	BNE TEST_DMA_Plus_4016R_SkipText1
	JSR WaitForVBlank
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $2370
	.byte "  $4016 Double-Read like NES  ", $FF
	JSR ResetScroll
TEST_DMA_Plus_4016R_SkipText1:
	LDA #5 ; Success code 1. NES / AV Famicom.
	RTS
	
DMA_Plus_4016R_TryFamicomControllerBehavior:
	LDA <$51
	ORA #7
	CMP <$50
	BNE FAIL_DMA_Plus_4016R
	;; END OF TEST ;;
	LDA <RunningAllTests
	BNE TEST_DMA_Plus_4016R_SkipText2
	JSR WaitForVBlank
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $2370
	.byte "$4016 Double-Read like Famicom", $FF
	JSR ResetScroll
TEST_DMA_Plus_4016R_SkipText2:
	LDA #9 ; Success code 2. Famicom.
	RTS
;;;;;;;
	FAIL_DMA_Plus_4016R:
	JMP TEST_Fail


	;;;;;;;;;;;;;;;;;;;;;;;;;
	;;; DMC Reload Timing ;;;
	;;;;;;;;;;;;;;;;;;;;;;;;;
TEST_DMCReloadTiming:
	;;; Test 1 [DMC Reload Timing]: Do precisely timed writes to $4010 update the reload-value of the DMC timer correctly? ;;;
	; Basically we have a loop here that reads from open bus at two precise moments.
	; - read 1 would overlap with a DMC DMA if the write to $4010 does not update the reload-value.
	; - read 2 would overlap with a DMC DMA if the write to $4010 does update the reload-value.
	;
	; A refresher on the DMC timer:
	; - Writing to $4010 determines the sample rate.
	; - The timer is reloaded with a specific value, and counts down to zero. (Well- actually it's an LFSR, but it's way easier to visualize/emulate it as a counter counting down to zero.)
	; - When it hits zero, it is reloaded with the value again.
	; - It does this eight times, triggering a DMC DMA when it hits zero for the eighth time.
	; 	- In other words, the RDY pin of the CPU is set on the cycle after this timer/LFSR is reloaded for the 8th time, indicating that all the bits of the shift register have been used.
	;	- This timing was verified using visual 2A03, which until recently was speculated that there could be a delay between the timer expiring and the DMA occurring. But nope!
	;
	; In this loop, for every iteration, increment X.
	; We delay by X CPU cycles relative to the moment the DMC timer reloads, but sync everything back up relative to when the DMA will occur.
	; We write to $4010, changing the DMC sample rate. This write will occur around the moment the DMC timer needs to reload.
	; - The question this test aims to answer is, will it reload with the old value, or the new value?
	; We read from open bus at two precise moments in time. First, when the DMC DMA would have occurred with the fast sample rate, then the second read is with the slow sample rate.
	; These reads get recorded in RAM, and we compare with an answer key that was determined by running this on real hardware.

TEST_DMCReloadTimingLoop:            ;
	JSR DMASync_50CyclesRemaining    ;
	; Using the fastest DMC Sample rate.
	; This means every reload should load the timer with 27 APU cycles remaining (54 CPU cycles).
	LDA #$4F                         ;
	STA $4010                        ; Loop + fastest rate.
	JSR Clockslide_44                ;
	; DMC DMA goes here.
	JSR ClockslideFromWord           ; Timing stuff.
	.word 326                        ; Timing stuff.
	TXA                              ; Timing stuff.
	JSR Clockslide37_Plus_A          ; Timing stuff.
	LDA #$40                         ; Timing stuff.
	                                 ;
	                                 ; Honestly, don't worry too much about the timing stuff.
	                                 ; The important thing is that we write to STA $4010 right before the DMC timer reloads.
	                                 ; This happens in a loop, and the loop runs 6 times with different timing each timer. Here's how each 6 iterations of the loop work out:
	                                 ; 0: The write to $4010 occurs 3 CPU cycles before the timer reloads. : The timer is reloaded with 428 CPU cycles.
	                                 ; 1: The write to $4010 occurs 2 CPU cycles before the timer reloads. : The timer is reloaded with 428 CPU cycles.
	                                 ; 2: The write to $4010 occurs 1 CPU cycle before the timer reloads.  : The timer is reloaded with 428 CPU cycles.
	                                 ; 3: The write to $4010 occurs on the same cycle the timer reloads.   : The timer is reloaded with 428 CPU cycles.
	                                 ; 4: The write to $4010 occurs 1 CPU cycle after the timer reloads.   : The timer is reloaded with 54 CPU cycles.
	                                 ; 5: The write to $4010 occurs 2 CPU cycles after the timer reloads.  : The timer is reloaded with 54 CPU cycles.
	                                 ;
	STA $4010                        ; !!! Write to address $4010 to change the sample rate. This write will be occurring around the same time the DMC timer needs to reload.
	                                 ; If the write to $4010 happens before the DMC timer reloads, the DMC timer will be reloaded with the slowest sample rate.
	                                 ; If the write to $4010 happens after the DMC timer reloads... well, the timer already reloaded so it still had the fastest sample rate.
	                                 ; Amusingly, this test also confirms that if the write to $4010 happens on the same cycle as the timer reloading, then the sample rate changes, and the DMC timer takes the new value.\
	                                 ; Now all we need to do is confirm if the DMC timer was reloaded with the fastest sample rate or the slowest sample rate.
	                                 ; This can be done with two precisely timed reads from open bus. One when the DMC DMA would occur with the faster rate, and one when it would occur with the slower rate.
	                                 ; And then we can just compare with the results that were recorded on consoles.
	TXA                              ; Timing stuff.
	TAY                              ; Timing stuff.
	DEY                              ; Timing stuff.
	.byte $30, $00                   ; Timing stuff. 3 cycles if Y is negative, 2 if positive.
	DEY                              ; Timing stuff.
	.byte $30, $00                   ; Timing stuff. 3 cycles if Y is negative, 2 if positive.
	DEY                              ; Timing stuff.
	.byte $30, $00                   ; Timing stuff. 3 cycles if Y is negative, 2 if positive.
	DEY                              ; Timing stuff.
	.byte $30, $00                   ; Timing stuff. 3 cycles if Y is negative, 2 if positive.
	DEY                              ; Timing stuff.
	.byte $30, $00                   ; Timing stuff. 3 cycles if Y is negative, 2 if positive.
	DEY                              ; Timing stuff.
	.byte $30, $00                   ; Timing stuff. 3 cycles if Y is negative, 2 if positive.
	                                 ; Timing stuff. in total, 32 cycles, and we balance out the +A from earlier.
	TXA                              ; We're reading two values, so let's store them in RAM neighboring each other.
	ASL A                            ; I'll just multiply X (what iteration of this loop are we on?) by two.
	TAY                              ; And we'll use the Y register for the indexing when writing this stuff to RAM.
	JSR Clockslide_14                ; Small delay to sync up with the DMA.
	LDA $4000                        ; If the DMC timer was reloaded with the fast sample rate, the DMC DMA happens during this read
	STA $500, Y                      ;  - In other words, you would see $00 from this read if the DMA occurred, and $40 if the DMA did not occur.
	JSR ClockslideFromWord           ; Delay for the other DMA window.
	.word 365                        ; ^
	LDA $4000                        ; If the DMC timer was reloaded with the slow sample rate, the  DMC DMA happens during this read
	STA $501, Y                      ;  - In other words, you would see $00 from this read if the DMA occurred, and $40 if the DMA did not occur.
	                                 ;
	INX                              ; Let's run this in a loop, delaying by 1 additional cycle each loop before to write to $4010.
	CPX #6                           ; And we'll do this six times.
	BNE TEST_DMCReloadTimingLoop     ;
	                                 ;
	LDX #0                           ;
TEST_DMCReloadTiming_KeyLoop:        ; I had to move the answer key somewhere else in the ROM to fit it in. (I'm running out of bytes.)
	LDA $500, X                      ; The pattern should be "Early, Early, Early, Early, Late, Late"
	CMP TEST_DMCReloadTiming_Key, X  ; Which looks like "40 00" "40 00" "40 00" "40 00" "00 40" "00 40"
	BNE FAIL_DMCReloadTiming         ; Which suggests that writing to $4010 on the same APU cycle that the timer reloads does in-fact use the new value.
	INX                              ;
	CPX #12                          ;
	BNE TEST_DMCReloadTiming_KeyLoop ;
	                                 ;
	;; End of Test ;;                ;
	LDA #1                           ;
	RTS                              ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	
FAIL_DMCReloadTiming:
	JMP TEST_Fail
	
TEST_DMCReloadTiming_Key:
	.byte $40, $00, $40, $00, $40, $00, $40, $00, $00, $40, $00, $40
	
;;;;;;;
	.bank 2	; If I don't do this, the ROM won't compile.
	.org $C000
	; and 33 00s in a row for a nice and neat silent DPCM sample.
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00

FAIL_ControllerStrobing:
	JMP TEST_Fail
	
TEST_ControllerStrobing:
	;;; Test 1 [Controller Strobing] The controller is only strobed if the value written to $4016 has a 1 in bit 0.
	; This test only works if controller 1 is pressing either no buttons, or only A.
		
	LDA #2
	STA $4016	; does not strobe the controller.
	LDA #0
	STA $4016
	JSR ReadControllerInto50_and_A
	AND #$7F
	CMP #$7F
	BNE FAIL_ControllerStrobing
	INC <ErrorCode
	
	;;; Test 2 [Controller Strobing] The controller is only strobed if the value written to $4016 has a 1 in bit 0. (continued)
	LDA #3
	STA $4016 ; does strobe the controller.
	LDA #0
	STA $4016
	JSR ReadControllerInto50_and_A
	AND #$7F
	BNE FAIL_ControllerStrobing	; the result should be $00
	INC <ErrorCode

	;;; Test 3 [Controller Strobing]: Do controller strobes only happen when the CPU transitions from a get cycle to a put cycle? ;;;
	; This test will run DEC $4016
	; cycle 1: read the opcode
	; cycle 2: read the operand (low byte)
	; cycle 3: read the operand (high byte)
	; cycle 4: read from address $4016 ($41)
	; cycle 5: write ($41) to $4016, then DEC to ($40)
	; cycle 6: write ($40) to $4016
	;
	; This results in a 1-cycle strobe of the controller ports!
	; - if that 1-cycle strobe happens on a get cycle, the controllers actually aren't strobed at all! (See the next error code)
	; - But if the strobe occurs on a put cycle, the controllers DO get strobed.
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync CPU with "get" cycle.
	DEC $4016 ; (get) (put) (get) (put) (get) [PUT] [GET] : this should strobe the controller.
	JSR ReadControllerInto50_and_A
	AND #$7F
	BNE FAIL_ControllerStrobing	; the result should be $00
	INC <ErrorCode

	;;; Test 4 [Controller Strobing]: Do controller strobes only happen when the CPU transitions from a get cycle to a put cycle? (continued) ;;;
	; This results in a 1-cycle strobe of the controller ports, however they actually aren't strobed at all!
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync CPU with "get" cycle.
	LDA <$00  ; (get) (put) (get) 3 CPU cycles.
	DEC $4016 ; (put) (get) (put) (get) (put) [GET] [PUT] this should not strobe the controller.
	JSR ReadControllerInto50_and_A
	CMP #$FF
	BNE FAIL_ControllerStrobing	; the result should be $FF
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_InstructionTiming_Looped_FFs:
	STA <$50 ; Store the opcode of the test in RAM.
	TXA 
	PHA ; Push X to the stack.
	LDX #$FF ; Set X to $FF. This is used for indexed absolute addressing that needs to cross a page boundary.
	LDY #$FF ; Set Y to $FF. This is used for indexed absolute addressing that needs to cross a page boundary.
	JMP TEST_InstructionTiming_Looped_Start ; Skip ahead.

TEST_InstructionTiming_Looped: ; For the tests that run in loops, just jump to this subroutine.
	STA <$50 ; Store the opcode of the test in RAM.
	TXA  
	PHA ; Push X to the stack.
	LDX #0 ; Reset X.
	LDY #0 ; Reset Y.
TEST_InstructionTiming_Looped_Start:;
	JSR CycleClockBegin ; Starts the clock.
	JSR $0050 ; This takes 12 cycles + the cycles of the instruction being tested.
	JSR CycleClockEnd ; Stop the clock, and put the total counted CPU cycles in the Y register.
	PLA ; Pull the old X register off the stack.
	TAX ; Restore X.
	STY $500 ; Store the value of the Y register (the number of cycles we counted) at address $500 for easy debugging.
	RTS
;;;;;;;


FAIL_InstructionTiming:
	JMP TEST_Fail

TEST_InstructionTiming:
	;;; Test 1 [Instruction Timing]: Can we use the open bus method of syncing the DMA?? ;;;
	LDA <result_DMCDMASync_PreTest
	CMP #1
	BNE FAIL_InstructionTiming
	INC <ErrorCode
	
	;;; Test 2 [Instruction Timing]: Is the DMA Timing Reliable enough for this test? ;;;
	JSR CheckDMATiming
	CPY #4 ; 
	BNE FAIL_InstructionTiming
	; To be honest, in order to make it this far, you're going to need some very accurate DMA timing, and I guess also "NOP" needs to be 2 cycles, for that matter.
	
	; Now we can see how long various instructions take.
	LDA #$60 ; RTS
	STA <$50
	STA <$51
	STA <$52 
	STA <$53 

	JSR CycleClockBegin
	JSR $0050 ; this takes 12 cycles
	JSR CycleClockEnd
	CPY #12
	BNE FAIL_InstructionTiming
	; If JSR + RTS does not equal 12 cycles, then we have a problem.
	; otherwise...
	INC <ErrorCode

	;;; Test 3 [Instruction Timing]: The immediate addressing mode takes 2 cycles ;;;
	; If you fail this test, press select to view the debug menu.
	; The value at address $50 (the bottom left of the upper block) will be the opcode tested which failed.
	
	LDX #0	
TEST_InstructionTiming_Loop_Imm:
	LDA TEST_InstructionTiming_Immediates, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+2 ; So let's see if this took 2 cycles.
	BNE FAIL_InstructionTiming
	INX
	CPX #11
	BNE TEST_InstructionTiming_Loop_Imm
	INC <ErrorCode
	
	;;; Test 4 [Instruction Timing]: The Zero Page addressing mode for non-Read-Modify-Write instructions take 3 cycles ;;;
	LDX #0
TEST_InstructionTiming_Loop_ZP:
	LDA TEST_InstructionTiming_ZPs, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+3 ; So let's see if this took 3 cycles.
	BNE FAIL_InstructionTiming2
	INX
	CPX #10
	BNE TEST_InstructionTiming_Loop_ZP
	INC <ErrorCode
	
	;;; Test 5 [Instruction Timing]: The Zero Page addressing mode for Read-Modify-Write instructions take 5 cycles ;;;
	LDX #0
TEST_InstructionTiming_Loop_ZP2:
	LDA TEST_InstructionTiming_ZP2s, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+5 ; So let's see if this took 5 cycles.
	BNE FAIL_InstructionTiming2
	INX
	CPX #6
	BNE TEST_InstructionTiming_Loop_ZP2
	INC <ErrorCode

	;;; Test 6 [Instruction Timing]: The Indexed Zero Page addressing mode for non-Read-Modify-Write instructions take 4 cycles ;;;
	LDX #0
TEST_InstructionTiming_Loop_iZP:
	LDA TEST_InstructionTiming_iZPs, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+4 ; So let's see if this took 4 cycles.
	BNE FAIL_InstructionTiming2
	INX
	CPX #10
	BNE TEST_InstructionTiming_Loop_iZP
	INC <ErrorCode

	;;; Test 7 [Instruction Timing]: The Indexed Zero Page addressing mode for Read-Modify-Write instructions take 6 cycles ;;;
	LDX #0
TEST_InstructionTiming_Loop_i2ZP:
	LDA TEST_InstructionTiming_iZP2s, X
	JSR TEST_InstructionTiming_Looped ; run the test
	STY $500  ; for easy debugging.
	CPY #12+6 ; So let's see if this took 6 cycles.
	BNE FAIL_InstructionTiming2
	INX
	CPX #6
	BNE TEST_InstructionTiming_Loop_i2ZP
	INC <ErrorCode
		BNE FAIL_InstructionTiming_Continue
FAIL_InstructionTiming2:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;
FAIL_InstructionTiming_Continue:
	;;; Test 8 [Instruction Timing]: The Absolute addressing mode for non-Read-Modify-Write instructions take 4 cycles ;;;
	LDX #0
TEST_InstructionTiming_Loop_A:
	LDA TEST_InstructionTiming_As, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+4 ; So let's see if this took 4 cycles.
	BNE FAIL_InstructionTiming2
	INX
	CPX #15
	BNE TEST_InstructionTiming_Loop_A
	INC <ErrorCode

	;;; Test 9 [Instruction Timing]: The Absolute addressing mode for Read-Modify-Write instructions take 6 cycles ;;;
	LDX #0
TEST_InstructionTiming_Loop_A2:
	LDA TEST_InstructionTiming_A2s, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+6 ; So let's see if this took 4 cycles.
	BNE FAIL_InstructionTiming2
	INX
	CPX #6
	BNE TEST_InstructionTiming_Loop_A2
	INC <ErrorCode
	
	;;; Test A [Instruction Timing]: The indexed Absolute addressing mode for STA instructions always take 5 cycles ;;;
	LDX #0
TEST_InstructionTiming_Loop_iA:
	LDA TEST_InstructionTiming_iAs, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+5 ; So let's see if this took 5 cycles.
	BNE FAIL_InstructionTiming2
	INX
	CPX #2
	BNE TEST_InstructionTiming_Loop_iA
	
	LDX #0
TEST_InstructionTiming_Loop_iA_2:
	LDA TEST_InstructionTiming_iAs, X
	JSR TEST_InstructionTiming_Looped_FFs ; run the test with the X and Y registers set to $FF
	CPY #12+5 ; So let's see if this took 5 cycles.
	BNE FAIL_InstructionTiming3
	INX
	CPX #2
	BNE TEST_InstructionTiming_Loop_iA_2
	INC <ErrorCode
	
	;;; Test B [Instruction Timing]: The indexed Absolute addressing mode for many instructions take an extra cycle if the page boundary was crossed. ;;;
	LDX #0
TEST_InstructionTiming_Loop_iAp:
	LDA TEST_InstructionTiming_iAs_plus, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+4 ; So let's see if this took 4 cycles.
	BNE FAIL_InstructionTiming3
	INX
	CPX #16
	BNE TEST_InstructionTiming_Loop_iAp
	
	LDX #0
TEST_InstructionTiming_Loop_i2Ap:
	LDA TEST_InstructionTiming_iAs_plus, X
	JSR TEST_InstructionTiming_Looped_FFs ; run the test with the X and Y registers set to $FF
	CPY #12+5 ; So let's see if this took 5 cycles.
	BNE FAIL_InstructionTiming3
	INX
	CPX #16
	BNE TEST_InstructionTiming_Loop_i2Ap
	INC <ErrorCode
	BNE TEST_InstructionTiming_Cont2
FAIL_InstructionTiming3:
	JMP TEST_Fail
TEST_InstructionTiming_Cont2:

	;;; Test C [Instruction Timing]: The indexed Absolute addressing mode for Read-Modify-Write instructions always take 7 cycles ;;;
	LDX #0
TEST_InstructionTiming_Loop_RMWiA:
	LDA TEST_InstructionTiming_iA2s, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+7 ; So let's see if this took 7 cycles.
	BNE FAIL_InstructionTiming3
	INX
	CPX #6
	BNE TEST_InstructionTiming_Loop_RMWiA
	
	LDX #0
TEST_InstructionTiming_Loop_2RMWiA:
	LDA TEST_InstructionTiming_iA2s, X
	JSR TEST_InstructionTiming_Looped_FFs ; run the test with the X and Y registers set to $FF
	CPY #12+7 ; So let's see if this took 7 cycles.
	BNE FAIL_InstructionTiming3
	INX
	CPX #6
	BNE TEST_InstructionTiming_Loop_2RMWiA
	INC <ErrorCode

	;;; Test D [Instruction Timing]: The Indirect, X instructions always take 6 cycles (well, except for the unofficial ones) ;;;
	LDA #05
	STA <$61
	STA <$60
	LDX #0
TEST_InstructionTiming_Loop_indX:
	LDA TEST_InstructionTiming_inX, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+6 ; So let's see if this took 5 cycles.
	BNE FAIL_InstructionTiming3
	INX
	CPX #8
	BNE TEST_InstructionTiming_Loop_indX
	INC <ErrorCode
	
	;;; Test E [Instruction Timing]: The Indirect, Y instructions take an extra cycle if a page boundary is crossed.;;;
	LDX #0
TEST_InstructionTiming_Loop_Yind:
	LDA TEST_InstructionTiming_inY, X
	JSR TEST_InstructionTiming_Looped ; run the test
	CPY #12+5 ; So let's see if this took 5 cycles.
	BNE FAIL_InstructionTiming4
	INX
	CPX #7
	BNE TEST_InstructionTiming_Loop_Yind
	LDX #0
TEST_InstructionTiming_Loop_Y2ind:
	LDA TEST_InstructionTiming_inY, X
	JSR TEST_InstructionTiming_Looped_FFs ; run the test with the X and Y registers set to $FF
	CPY #12+6 ; So let's see if this took 6 cycles.
	BNE FAIL_InstructionTiming4
	INX
	CPX #7
	BNE TEST_InstructionTiming_Loop_Y2ind
	INC <ErrorCode

	LDA $4015
	LDA #$40
	STA $4017

	;;; Test F [Instruction Timing]: The Implied instructions take 2 cycles.;;;
	; Make sure interrupts cannot happen:
	LDA #$40
	STA $4017
	LDA $4015
	LDX #0
TEST_InstructionTiming_Loop_Implied:
	LDA TEST_InstructionTiming_Implied, X
	STA <$50
	TXA
	PHA
	TSX ; Transfer stack pointer to X, so when TXS runs, we don't break anything.
	DEX ; Oh wait- we'll need to account for the stack pointer moving from the JSR.
	DEX ; Okay, now we're all set.
	LDY #$FF
	JSR CycleClockBegin
	JSR $0050 ; this takes 12 cycles + the cycles of the instruction being tested.
	JSR CycleClockEnd
	PLA ; PLA before branching to a fail condition.
	TAX
	STY $500  ; for easy debugging.
	CPY #12+2 ; So let's see if this took 6 cycles.
	BNE FAIL_InstructionTiming4
	INX
	CPX #22
	BNE TEST_InstructionTiming_Loop_Implied
	CLD
	INC <ErrorCode
	BNE TEST_InstructionTiming_Cont3
FAIL_InstructionTiming4:
	JMP TEST_Fail
TEST_InstructionTiming_Cont3:
	; The rest of the tests are not in loops.
	;;; Test G [Instruction Timing]: PHP takes 3 cycles ;;;
	JSR CycleClockBegin
	PHP
	JSR CycleClockEnd
	PLA
	STY $500  ; for easy debugging.
	CPY #3
	BNE FAIL_InstructionTiming4
	INC <ErrorCode
	
	;;; Test H [Instruction Timing]: PHA takes 3 cycles ;;;
	JSR CycleClockBegin
	PHA
	JSR CycleClockEnd
	PLA
	STY $500  ; for easy debugging.
	CPY #3
	BNE FAIL_InstructionTiming4
	INC <ErrorCode
	
	;;; Test I [Instruction Timing]: PLP takes 4 cycles ;;;
	PHA
	JSR CycleClockBegin
	PLP
	JSR CycleClockEnd
	STY $500  ; for easy debugging.
	CPY #4
	BNE FAIL_InstructionTiming4
	INC <ErrorCode

	;;; Test J [Instruction Timing]: PLA takes 4 cycles ;;;
	PHA
	JSR CycleClockBegin
	PLA
	JSR CycleClockEnd
	STY $500  ; for easy debugging.
	CPY #4
	BNE FAIL_InstructionTiming4
	INC <ErrorCode
	
	;;; Test K [Instruction Timing]: JMP takes 3 cycles ;;;
	JSR CycleClockBegin
	JMP TEST_InstructionTiming_JMP
TEST_InstructionTiming_JMP:
	JSR CycleClockEnd
	STY $500  ; for easy debugging.
	CPY #3
	BNE FAIL_InstructionTiming4
	INC <ErrorCode
	
	;;; Test L [Instruction Timing]: JSR takes 6 cycles ;;;
	JSR CycleClockBegin
	JSR TEST_InstructionTiming_JSR
TEST_InstructionTiming_JSR:
	JSR CycleClockEnd
	PLA
	PLA
	STY $500  ; for easy debugging.
	CPY #6
	BNE FAIL_InstructionTiming4
	INC <ErrorCode

	;;; Test M [Instruction Timing]: RTS takes 6 cycles ;;;
	LDA #HIGH(TEST_InstructionTiming_RTS-1)
	PHA
	LDA #LOW(TEST_InstructionTiming_RTS-1)
	PHA
	JSR CycleClockBegin
	RTS
TEST_InstructionTiming_RTS:
	JSR CycleClockEnd
	STY $500  ; for easy debugging.
	CPY #6
	BNE FAIL_InstructionTiming5
	INC <ErrorCode
	
	;;; Test N [Instruction Timing]: RTI takes 6 cycles ;;;
	LDA #HIGH(TEST_InstructionTiming_RTI)
	PHA
	LDA #LOW(TEST_InstructionTiming_RTI)
	PHA
	PHA
	JSR CycleClockBegin
	RTI
TEST_InstructionTiming_RTI:
	JSR CycleClockEnd
	STY $500  ; for easy debugging.
	CPY #6
	BNE FAIL_InstructionTiming5
	INC <ErrorCode
	
	;;; Test O [Instruction Timing]: BRK takes 7 cycles ;;;
	LDA #$40
	STA $600
	JSR CycleClockBegin
	BRK
	.byte $00 ; BRK is compiled as 1 byte for some reason.
	JSR CycleClockEnd
	STY $500  ; for easy debugging.
	CPY #6+7
	BNE FAIL_InstructionTiming5
	INC <ErrorCode
	
	;;; Test P [Instruction Timing]: JMP (indirect) takes 5 cycles ;;;
	LDA #LOW(TEST_InstructionTiming_JMPIndirect)
	STA <$00
	LDA #HIGH(TEST_InstructionTiming_JMPIndirect)
	STA <$01
	JSR CycleClockBegin
	JMP [$0000]
TEST_InstructionTiming_JMPIndirect:
	JSR CycleClockEnd
	STY $500  ; for easy debugging.
	CPY #5
	BNE FAIL_InstructionTiming5

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;
FAIL_InstructionTiming5:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_InstructionTiming_Immediates:
	.byte $09, $29, $49, $69, $A0, $A2, $A9, $C0, $C9, $E0, $E9

TEST_InstructionTiming_ZPs:
	.byte $05, $25, $45, $65, $85, $86, $A5, $A6, $C5, $E5
	
TEST_InstructionTiming_ZP2s:
	.byte $06, $26, $46, $66, $C6, $E6

TEST_InstructionTiming_iZPs:
	.byte $15, $35, $55, $75, $95, $96, $B5, $B6, $D5, $F5
	
TEST_InstructionTiming_iZP2s:
	.byte $16, $36, $56, $76, $D6, $F6

TEST_InstructionTiming_As:
	.byte $0D, $2C, $2D, $4D, $6D, $8C, $8D, $8E, $AC, $AD, $AE, $CC, $CD, $EC, $ED

TEST_InstructionTiming_A2s:
	.byte $0E, $2E, $4E, $6E, $CE, $EE

TEST_InstructionTiming_iAs:
	.byte $99, $9D
	
TEST_InstructionTiming_iAs_plus:
	.byte $19, $1D, $39, $3D, $59, $5D, $79, $7D, $B9, $BC, $BD, $BE, $D9, $DD, $F9, $FD

TEST_InstructionTiming_iA2s:
	.byte $1E, $3E, $5E, $7E, $DE, $FE

TEST_InstructionTiming_inX:
	.byte $01, $21, $41, $61, $81, $A1, $C1, $E1

TEST_InstructionTiming_inY:
	.byte $11, $31, $51, $71, $B1, $D1, $F1

TEST_InstructionTiming_inY_STA:
	.byte $91

TEST_InstructionTiming_Implied:
	CLC
	ASL A
	SEC
	LSR A
	CLI
	ROL A
	SEI
	ROR A
	DEY
	TXA
	TYA
	TXS
	TAY
	TAX
	CLV
	TSX
	INY
	DEX
	CLD
	INX
	NOP
	SED
;;;;;;;

TEST_IFlagLatency_IRQ:
	STX <$50
	LDA #0	
	STA $4010	; disable the DMA IRQ
	STA $4015	; This step should NOT be required, since I'm acknowledging the IRQ.
	LDA $4015	; Acknowledge the APU Frame Counter IRQ as well, for good measure.
	LDA #$40
	STA $4017	; might as well play it extra safe.
	PLA
	STA <$51
	PLA 
	STA <$52
	PLA
	STA <$53
	PHA
	LDA <$52
	PHA
	LDA <$51
	PHA	
	RTI
;;;;;;;

TEST_IFlagLatency_IRQ2:
	INY
	STY <$51
	BEQ TEST_IFlagLatency_IRQ2_DontAcknowledgeIRQ
	STX <$50
	LDA #0	
	STA $4010	; disable the DMA IRQ
	STA $4015	; This step should NOT be required, since I'm acknowledging the IRQ.
TEST_IFlagLatency_IRQ2_DontAcknowledgeIRQ:
	RTI
;;;;;;;

TEST_IFlagLatency_StartTest:
	SEI
	LDA #0
	LDY #$FF
	STA <$50
	STA <$51
	JSR DMASync_50CyclesRemaining
	LDX #0		; +2
	LDA #$8F	; +2
	STA $4010	; +4 (enable the DMA IRQ)
	JSR Clockslide_34 ; +34
	RTS			; +6
;;;;;;;

TEST_IFlagLatency_StartTest_10ExtraCycles:
	SEI
	LDA #0
	LDY #$FF
	STA <$50
	STA <$51
	JSR DMASync_50CyclesRemaining
	LDX #0		; +2
	LDA #$8F	; +2
	STA $4010	; +4 (enable the DMA IRQ)
	JSR Clockslide_24 ; +24
	RTS			; +6
;;;;;;;

TEST_IFlagLatency_IRQPrep:
	LDA #$4C
	STA $600
	LDA #LOW(TEST_IFlagLatency_IRQ)
	STA $601
	LDA #HIGH(TEST_IFlagLatency_IRQ)
	STA $602
	RTS
;;;;;;;

FAIL_IFlagLatency1:
	JMP FAIL_IFlagLatency

TEST_IFlagLatency:
	; How this works.
	; The IRQ occurs when the CPU polls for interrupts, the "IRQ Level Detector" is low, and the I flag of the CPU is not set.
	; As an emulator developer, this poses 2 questions. What sets the IRQ Level Detector low, and when does the CPU poll for interrupts?
	; In an NROM cartridge, there are 2 ways the IRQ Level Detector is set low:
	;	- If the DMC DMA's IRQ flag is set and the final byte of a DMC sample finishes playing. (this is the method used for this test)
	;	- If the APU's frame counter IRQ is enabled, and the frame counter reaches the end of its sequence in mode 0.
	; If the level detector is left low, an IRQ will happen again if the I flag is disabled. (The interrupt sets the I flag. Otherwise it would be an infinite slide of interrupts)
	; The only way the IRQ Level Detector is set high again is by "acknowledging the IRQ".
	; With the DMC DMA IRQ method, we acknowledge the IRQ by writing to $4010 to disable the IRQ.
	;
	; To understand the timing of IRQ Level Detector, We need to talk about a CPU cycle in even more depth.
	; The clock line of the 6502 (called φ0) is used to form two separate clock inputs. "φ1" is raised when φ0 is low. "φ2" is raised when φ0 is high.
	; You can imagine a CPU cycle in 2 halves. φ1 and φ2.
	;    ......:...........:...........:...........:...........:...........:...........:......
	;    ┐     ┌─────┐     ┌─────┐     ┌─────┐     ┌─────┐     ┌─────┐     ┌─────┐     ┌─────┐     
	; φ0 │     │     │     │     │     │     │     │     │     │     │     │     │     │     │  
	;    └─────┘     └─────┘     └─────┘     └─────┘     └─────┘     └─────┘     └─────┘     └
	;    [φ1]  [φ2]  [φ1]  [φ2]  [φ1]  [φ2]  [φ1]  [φ2]  [φ1]  [φ2]  [φ1]  [φ2]  [φ1]  [φ2]  
	; During φ2 of each CPU cycle, (The timing of this is important when it comes to CPU/PPU Clock alignments, since the PPU is clocked 3 times as often as the CPU clock), the IRQ Level Detector is connected to the IRQ line of the 6502.
	; 
	; Finally, let's talk about "interrupt polling"
	; Just because the IRQ line is set (and the I flag is not), that doesn't mean an IRQ will happen on the next CPU cycle.
	; The CPU needs to poll for interrupts, and this happens (typically*) before the final CPU cycle of an instruction. If an interrupt was detected, then the following instruction will be an interrupt. (This also applies to the NMI)
	; *A branch that isn't taken only polls once before the second cycle, while a branch that is taken additionally polls right before the fourth cycle. (in total, 2 polls.)
	;	- This means that a branch that doesn't cross a page boundary will have the "interrupt delay". See the breakdown below.
	;	- BRK seems to poll before cycle 2, 3, 4, and 5, notably not polling before cycles 6 and 7. This might be the cause of "Interrupt Hijacking"?
	;
	; And this process of polling is directly the cause for the latency in clearing the interrupt flag. Here are the order of operations:
	;	- Assume the I flag is set. (Interrupts will not occur until cleared)
	;	- The IRQ Level Detector is pulled low.
	;	- on φ2, this is detected, and the IRQ pin of the 6502 is set.
	;	- a CLI instruction runs:
	;		- Cycle 1: read the opcode, $58. (An interrupt did not occur, so we keep it)
	;		- Interrupt polling: The I flag is set, so the interrupt does not occur.
	;		- Cycle 2, dummy read, and then clear the I flag.
	;	- The next instruction occurs. Let's say it's a NOP.
	;		- Cycle 1: read the opcode, $EA. (An interrupt did not occur, so we keep it)
	;		- Interrupt polling: The I flag is not set, so the interrupt does occur!!!
	;		- Cycle 2: dummy read.
	;	- The next instruction occurs, but now we're running an interrupt!
	;
	; And you can follow this logic to see why the RTI instruction can update the I flag and be followed by another interrupt immediately:
	;	- Assume the I flag is set. (Interrupts will not occur until cleared)
	;	- The IRQ Level Detector is pulled low.
	;	- on φ2, this is detected, and the IRQ pin of the 6502 is set.
	;	- an RTI instruction runs:
	;		- Cycle 1: read the opcode, $40. (An interrupt did not occur, so we keep it)
	;		- Cycle 2: Dummy read
	;		- Cycle 3: Dummy read at the stack pointer
	;		- Cycle 4: Read from the stack, and copy the values to the processor flags. (Updates the I flag) Also increment the address bus low byte.
	;		- Cycle 5: Read from the stack, this value is held in the data latch. Also increment the address bus low byte.
	;		- Interrupt polling: The I flag is not set, so the interrupt does occur!!!
	;		- Cycle 6: Update the low byte of the PC, Read from the stack, update the high byte of the PC, and copy the low byte of the address bus into the stack pointer.
	;	- The next instruction occurs, but now we're running an interrupt, since the I flag was updated before polling!
	;
	; Let's also walk through that example with the branches, since I'll be testing for it.
	;	- Assume the I flag is clear. (Interrupts will occur)
	;	- Assume The IRQ Level Detector is pulled high. (It will be pulled low mid-instruction for this example)
	;	- The Z flag is set.
	;	- A BEQ instruction runs:
	;		- Cycle 1: read the opcode, $F0. (An interrupt did not occur, so we keep it)
	;		- Interrupt polling: The IRQ line is not set, so the interrupt does not occur.
	;		- It's time for φ2, and let's say that this was timed such that the IRQ Level Detector went low just in time for this cycle, so the IRQ line is now set.
	;		- Cycle 2: Read the operand, check the value of the Z Flag. It is set, so the instruction isn't over yet.
	;		- Cycle 3: Dummy read, move the PC according to the value read in the operand. Let's say the page boundary was not crossed. (End of instruction)
	;	- Welp, the interrupts were not polled after the IRQ line was set, so the interrupt won't occur until after the next instruction.
	;
	; And by extension, you can follow this logic for the following instructions:
	; 	- SEI: Polls happen before the I flag is set.
	;	- PLP: Polls happen before the I flag is pulled off the stack.	
	;
	; And the test works by simply running an instruction that updates the I flag, running an INX, then the IRQ should run, storing X somewhere. We can see how long the delay was by measuring the value we stored.

	JSR TEST_IFlagLatency_IRQPrep
	
	LDA #0	
	STX $4010	; disable the DMA IRQ
	LDA #$40
	STA $4017	; disable the frame counter IRQ's

	;;; Test 1 [Interrupt Flag Latency]: Does the IRQ happen at all? ;;;
	JSR TEST_IFlagLatency_StartTest ; clear address $50, and sync with DMA. X=0
	LDA #$5A
	; DMA should happen here.
	STA <$50
	JSR Clockslide_50 ; The timing of the IRQ Level detector is not what we are testing for here, so we'll stall for a bit. We *will* time for that in a few tests, but not right now.
	CLI			; +2
	NOP
	; IRQ should happen here.
	NOP
	LDA <$50	; the IRQ routine will overwrite this value, so it should be $00 instead of $5A
	BNE FAIL_IFlagLatency1
	INC <ErrorCode

	;;; Test 2 [Interrupt Flag Latency]: Does the IRQ happen immediately after CLI, or after the following instruction? ;;;
	JSR TEST_IFlagLatency_StartTest ; clear address $50, and sync with DMA. X=0
	NOP
	; DMA should happen here.
	JSR Clockslide_50 ; Wait for IRQ to be ready
	INX ; X=1
	CLI
	; The IRQ isn't detected until the end of the *next* instruction.
	INX	; X=2
	; IRQ should happen here.
	INX
	LDA <$50
	CMP #02
	BNE FAIL_IFlagLatency1
	INC <ErrorCode
	
	;;; Test 3 [Interrupt Flag Latency]: Does SEI immediately prevent the IRQ from happening? (it should not) ;;;
	JSR TEST_IFlagLatency_StartTest ; clear address $50, and sync with DMA. X=0
	NOP
	; DMA should happen here.
	JSR Clockslide_50 ; Wait for IRQ to be ready
	INX
	CLI
	SEI
	; The interrupt has already been detected before the I flag was set, so the IRQ will happen here. (The IRQ is acknowledged so it doesn't happen twice/infinitely in this test)
	INX
	LDA <$50
	CMP #01
	BNE FAIL_IFlagLatency1
	INC <ErrorCode

	;;; Test 4 [Interrupt Flag Latency]: Check if the interrupt flag was pushed to the stack in the previous test (it should be) ;;;
	TSX
	DEX
	DEX
	LDA $100, X
	AND #flag_i ; the I flag is #$04
	BEQ FAIL_IFlagLatency1
	INC <ErrorCode

	;;; Test 5 [Interrupt Flag Latency]: Does the IRQ run again immediately after the RTI in SEI CLI? (it should) ;;;
	LDA #LOW(TEST_IFlagLatency_IRQ2)
	STA $601
	LDA #HIGH(TEST_IFlagLatency_IRQ2)	; change the IRQ pointer. This new one only acknowledges the IRQ the second time it occurs.
	STA $602
	JSR TEST_IFlagLatency_StartTest ; clear address $50, and sync with DMA. X=0
	NOP
	; DMA should happen here.
	JSR Clockslide_50 ; Wait for IRQ to be ready
	CLI
	INX
	; IRQ should happen here.
	; Second IRQ should happen here.
	INX ; If this happens before the IRQ, you fail the test.
	SEI
	LDA <$51 ; Did the IRQ run twice? (This uses the Y register, incremented in every IRQ, initialized to $FF, so $FF + 2 = 1. CMP #1.
	CMP #1
	BNE FAIL_IFlagLatency1
	LDA <$50 ; Did the second IRQ run before the second INX?
	CMP #1
	BNE FAIL_IFlagLatency2
	INC <ErrorCode

	;;; Test 6 [Interrupt Flag Latency]: RTI updates the I flag before the check for an interrupt ;;;
	JSR TEST_IFlagLatency_IRQPrep ; Re-set up the original IRQ routine.
	; This next test uses and RTI, so let's set up the return address and flags.
	LDA #HIGH(TEST_IFlagLatency_RTI)
	PHA
	LDA #LOW(TEST_IFlagLatency_RTI)
	PHA
	LDA #flag_i ; the I flag is #$04
	PHA
	JSR TEST_IFlagLatency_StartTest ; clear address $50, and sync with DMA. X=0
	NOP
	; DMA should happen here.
	JSR Clockslide_50 ; Wait for IRQ to be ready
	LDA #$5A
	STA <$50 ; The IRQ routine would overwrite this. The IRQ should not occur in this test.
	CLI
	RTI	
TEST_IFlagLatency_RTI:
	; The IRQ should not occur, as the RTI instruction updates the flags before polling for interrupts. RTI should pull off the flags such that the I flag is set, preventing interrupts.
	INX	; Really not necessary, as the IRQ should not happen, so no matter what the value of X is, if $50 is overwritten, the test fails.
	INX	; Really not necessary, as the IRQ should not happen, so no matter what the value of X is, if $50 is overwritten, the test fails.
	LDA <$50
	CMP #$5A
	BNE FAIL_IFlagLatency2
	INC <ErrorCode

	;;; Test 7 [Interrupt Flag Latency]: Does the IRQ happen immediately after PLP, or after the following instruction? ;;;
	JSR TEST_IFlagLatency_StartTest ; clear address $50, and sync with DMA. X=0
	NOP
	; DMA should happen here.
	JSR Clockslide_50 ; Wait for IRQ to be ready
	LDA #0
	PHA
	PLP	; Pull off the flags. I flag is NOT set.
	INX
	; IRQ should happen here.
	INX ; If this happens before the IRQ, you fail the test.
	LDA <$50
	CMP #01
	BNE FAIL_IFlagLatency2
	INC <ErrorCode
	
	;;; Test 8 [Interrupt Flag Latency]: Does the IRQ happen at the correct CPU cycle? ;;;
	; In order to test the Interrupt polling behavior of branches, we need the IRQ to happen at the correct CPU cycle.
	; Let's check if it does!
	JSR TEST_IFlagLatency_StartTest ; clear address $50, and sync with DMA. X=0
	CLI			; +2
	; DMA should happen here
	INX
	; IRQ should happen here.
	INX
	LDA <$50	; the IRQ routine will overwrite this value, so it should be $00 instead of $5A
	CMP #01
	BNE FAIL_IFlagLatency2
	INC <ErrorCode

	;;; Test 9 [Interrupt Flag Latency]: Do branches poll for interrupts before cycle 2? (They should) ;;;
	JSR TEST_IFlagLatency_StartTest ; clear address $50, and sync with DMA. X=0
	LDA <$50
	; DMA should happen here.
	CMP #$5A
	CLV	; clear overflow flag.
	CLI	
	BVS	TEST_IFlagLatency_Branch1	; This branch will NOT be taken.
TEST_IFlagLatency_Branch1:
	; IRQ should happen here.
	INX 
	LDA <$50
	BNE FAIL_IFlagLatency2
	INC <ErrorCode
	
	;;; Test A [Interrupt Flag Latency]: Do branches poll for interrupts before cycle 3? (They should not) ;;;
	JSR TEST_IFlagLatency_StartTest_10ExtraCycles ; clear address $50, and sync with DMA. X=0. We have 12 cycles until the DMA instead of the usual 2 these tests have used.
	LDA #$5A ; +2 (10 cycles until DMA)
	STA <$50 ; +3 (7 cycles until DMA)
	LDA <ErrorCode ; +3 cycles (4 cycles until DMA). This is also using a known non-zero-value, so this branch WILL be taken.
	CLI		 ; +2 cycles (2 cycles until DMA)
	BNE TEST_IFlagLatency_Branch2 ; [1: read opcode] (poll for interrupts, no interrupts) [2: read operand] [DMC DMA, set IRQ Level detector low] [3: move the PC] (End of instruction. did not poll again).
TEST_IFlagLatency_Branch2:
	INX
	; IRQ should happen here.
	LDA <$50
	CMP #$01
	BNE FAIL_IFlagLatency2
	INC <ErrorCode
	; And hey, if you pass this one, keep in mind that I only test with BNE here, but this applies to every branch, not just BNE.
	
	; This next test needs to occur at a known page boundary, so let's jump to approximately address $FE00.
	; It doesn't return, so the end of the test just happens out there.
	JMP TEST_IFlagLatency_PageBoundaryTest ; TEST B Occurs HERE!

FAIL_IFlagLatency2:
	JMP FAIL_IFlagLatency

TEST_IFlagLatency_Test_C:
	;;; Test C [Interrupt Flag Latency]: A real quick ppu IO open bus pre-requisite check ;;;
	; Test E is pretty wild, and involves jumping to a PPU register. To prevent a crash, I need to verify that jumping there is safe.
	LDA #$44
	STA $2002
	LDA #0
	LDA $3FA5 ; Specifically where the PC will end up at some point during test E
	CMP #$44
	BNE FAIL_IFlagLatency2
	INC <ErrorCode

	;;; Test D [Interrupt Flag Latency]: A real quick open bus pre-requisite check ;;;
	; Test E is pretty wild, and involves jumping to open bus. To prevent a crash, I need to verify that jumping there is safe.
	
	LDA #$5A
	STA $2002	; ppu bus is now $5A
	LDX #$10
	LDA $3FF0, X; Read ppu bus, read open bus. (this works on an everdrive too.)
	CMP #$5A
	BNE FAIL_IFlagLatency2
	
	; We also need to confirm that the DMC DMA is able to update the data bus.
	LDA <result_DMCDMASync_PreTest
	BEQ FAIL_IFlagLatency2
	INC <ErrorCode
	
	;;; Test E [Interrupt Flag Latency]: What if the first poll detects an interrupt, but the flag is cleared before the second poll? ;;;
	; The plan:
	; At address $4013
	; 1.) Read opcode $90
	; - poll for interrupts, (IRQ Level detector is high)
	; 2.) Read operand $90
	; 3.) Dummy read $4015 (clearing IRQ flag), move PC
	; - poll for interrupts, (IRQ Level detector is low)
	; 4.) Dummy read, update PCH.
	
	; This will also branch to $3FA5, reading from PPU IO Open bus to grab an RTS.

	; Does an IRQ occur after the branch? Let's find out!

	JSR WaitForVBlank
	LDA $4015 ; acknowledge all possible IRQ's
	LDA #$40
	STA $4017 ; acknowledge all possible IRQ's
	CLI		  ; Clear the CPU's interrupt suppression flag.
	
	LDX #$5A
	LDA #0
	STA <$50
	
	JSR DMASyncWith90
	LDA #$4F
	STA $4010
	; 50 CPU cycles until DMA.
	JSR Clockslide_50
	; [DMC DMA. This takes 4 cycles, next CPU cycle is a "put" cycle.]
	; Run a 4-cycle DMC DMA every 432 CPU cycles. Unless of course, it lands on a write cycle, in which case it is delayed and only lasts 3 cycles.
	; We need to make sure a DMC DMA will occur somewhere between 0 and 5 CPU cycles before the Frame Counter IRQ Flag is set and polled.
	JSR Clockslide_300 ; NOTE: do not optimize with ClockslideFromWord, as write cycles throw off the DMC DMA timing.
	JSR Clockslide_50  ; ^
	JSR Clockslide_43  ; ^
	LDA #$00
	STA $4017 ; 4-step mode, clear IRQ flag (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	JSR Clockslide_20000 ; NOTE: do not optimize with ClockslideFromWord, as write cycles throw off the DMC DMA timing.
	JSR Clockslide_9000  ; ^
	JSR Clockslide_500   ; ^
	JSR Clockslide_41    ; ^
	LDA #$60
	STA $2002 ; Set ppu read buffer to RTS
	CLC
	JSR $4013
	;[DMC DMA. 4 cycles. Data bus = $90]
	;(put cycle) Read Opcode: $90
	; poll for interrupts, (IRQ Level detector is high)
	;(get cycle) Read Operand: $90
	;(put cycle) Dummy read $4015.
	; (transition from put to get: the Frame Counter Interrupt flag is cleared)
	; poll for interrupts, (IRQ Level detector is low)
	;(get cycle) Dummy read.
	
	; This will run `BCC $3FA5`
	; Where the CPU will read the value of $60 from the PPU Read Buffer.
	
	; Surprise! the IRQ *DOES* occur after the branch!
		
	LDA <$50
	CMP #$5A
	BNE FAIL_IFlagLatency ; Verify the IRQ occurred by checking if $5A was written to address $50
	LDA <$51
	CMP #$20
	BNE FAIL_IFlagLatency ; Verify the correct value of the status flags
	LDA <$52
	CMP #$A5
	BNE FAIL_IFlagLatency ; Verify the IRQ occurred from the correct address.
	LDA <$53
	CMP #$3F
	BNE FAIL_IFlagLatency ; Verify the IRQ occurred from the correct address.

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_IFlagLatency:
	SEI
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;


TEST_NmiAndBrk_BRK:
	INC <$52          ; Increment $52 (We use this outside this routine to check if this routine ran at all.)
	JSR Clockslide_50 ; We need to make sure a significantly incorrect NMI timing won't result in the value of the stack pointer getting stored in <$50
	TSX               ; We want to read the status flags that the BRK pushed to the stack. Transfer the stack pointer to X.
	LDA $101,X        ; Read the flags without running PLA, since PLA pokes them a bit.
	LDX <$50          ; Load X from the loop counter.
	STA $520,X        ; Store the results at $520, X.
	RTI               ; Return.
;;;;;;;;;;;;;;;;;;;;;;;

TEST_NmiAndIrq_IRQ:
	INC <$52          ; Increment $52 (We use this outside this routine to check if this routine ran at all.)
	JSR Clockslide_50 ; We need to make sure a significantly incorrect NMI timing won't result in the value of the stack pointer getting stored in <$50
	TSX               ; We want to read the status flags that the BRK pushed to the stack. Transfer the stack pointer to X.
	LDA $101,X        ; Read the flags without running PLA, since PLA pokes them a bit.
	ORA #4            ;
	STA $101,X        ; I'd prefer if this didn't infinitely loop, and I'd also like to not have to wait for the IRQ line to be set again, so we're not acknowledging it.
	LDX <$50          ; Load X from the loop counter.
	STA $540,X        ; Store the results at $520, X.
	RTI               ; Return.
;;;;;;;;;;;;;;;;;;;;;;;

TEST_NmiAndBrk_NMI:
	INC <$51          ; Increment $51 (We use this outside this routine to check if this routine ran at all.)
	JSR Clockslide_50 ; We're just copying what TEST_NmiAndBrk_BRK did for simplicity.
	TSX               ; We want to read the status flags that the BRK pushed to the stack. Transfer the stack pointer to X.
	LDA $101,X        ; read the flags without running PLA, since PLA pokes them a bit.
	LDX <$50          ; Load X from the loop counter.
	STA $500,X        ; Store the results at $500, X.
	RTI               ; Return.
;;;;;;;;;;;;;;;;;;;;;;;

TEST_NmiAndIrq_NMI:
	INC <$51          ; Increment $52 (We use this outside this routine to check if this routine ran at all.)
	JSR Clockslide_50 ; We need to make sure a significantly incorrect NMI timing won't result in the value of the stack pointer getting stored in <$50
	TSX               ; We want to read the status flags that the BRK pushed to the stack. Transfer the stack pointer to X.
	LDA $101,X        ; Read the flags without running PLA, since PLA pokes them a bit.
	ORA #4            ;
	STA $101,X        ; I'd prefer if this didn't infinitely loop, and I'd also like to not have to wait for the IRQ line to be set again, so we're not acknowledging it.
	LDX <$50          ; Load X from the loop counter.
	STA $500,X        ; Store the results at $520, X.
	RTI               ; Return.
;;;;;;;;;;;;;;;;;;;;;;;
	
	;;;;;;;;;;;;;;;;;;;;;;;
	;;; NMI Overlap BRK ;;;
	;;;;;;;;;;;;;;;;;;;;;;;	
TEST_NmiAndBrk:
	LDA #$09                           ; We want to write `ORA #$80` at the start of the NMI/BRK routines. This would set the CPU's Negative Flag, which we can see get pushed to the stack if the interrupts are spaced out.
	STA $600                           ; So we write to $600 and $700.
	STA $700                           ;
	LDA #$80                           ;
	STA $601                           ;
	STA $701                           ;
	LDA #$4C                           ; JMP opcode.
	STA $602                           ;
	STA $702                           ;
	LDA #Low(TEST_NmiAndBrk_BRK)       ;
	STA $603                           ;
	LDA #High(TEST_NmiAndBrk_BRK)      ; change the IRQ pointer.
	STA $604                           ;
	LDA #Low(TEST_NmiAndBrk_NMI)       ;
	STA $703                           ;
	LDA #High(TEST_NmiAndBrk_NMI)      ; change the NMI pointer.
	STA $704                           ;
	;;; Test 1 [NMI overlap BRK]: BRK should skip the following byte. ;;;
	; This test is about Interrupt Hijacking.
	; Here's how it works:
	; After an NMI or BRK, read the value pushed to the stack, and store at $500,X or $520,X respectively.
	; Then just read all the values and compare with an answer key.
	;
	; We're going to need to count cycles for every instruction so we can line this up.
	; In an older form of this test, I re-synced to VBlank for every loop, and that resulted in this test taking around 11.5 seconds.
	; I would like this updated version of this test to *not* take that long, so we're only going to sync to VBlank once and then count cycles to make the NMI land at the right time each loop.
	LDX #0                             ; Set X to zero for this upcoming loop.
	TXA                                ;
	JSR VblSync_Plus_A                 ; Sync the next instruction to scanline 241, dot 0. (This takes upwards of a third of a second.)
	                                   ; Rendering is already disabled.
	                                   ; The next NMI is in one frame. (and one ppu cycle... and then one and a half more cpu cycles.)
	LDA $2002                          ; +4 cycles, prevent the NMI from happening
	JSR ClockslideFromWord             ; Wait until the BRK instruction would land just briefly before vblank.
	.word 29729                        ;
	JSR EnableNMI                      ; +25 cycles.
	SEI                                ; Set up the flags for the test.
	CLC                                ; Set up the flags for the test.
	CLV                                ; Set up the flags for the test.
	LDA #0                             ; Set up the flags for the test.
TEST_NmiAndBrk_Loop:                   ; We intend to run 29780.66666667 CPU cycles per loop, pushing the NMI closer by 1 PPU cycle each loop.
	NOP                                ; 2 cycles of padding.
	BRK                                ; BRK will return *after* this upcoming INY, since it only gets compiled to [$00]. 180 CPU cycles will pass before the INX instruction.
	INY	                               ; This should get skipped! I repeat: you should not execute this INY instruction. The RTI instruction will return the PC to the INX instruction.
	INC <$50                           ; +3 cycles, Address $50 is the loop counter.
	LDA <$51                           ; +3
	BNE TEST_NmiAndBrk_ConfirmNMI      ; +3 or +90
	                                   ; We have just confirmed the NMI did not happen, which means we need to add an additional 87 CPU cycles. (+1 because the branch here was not taken)
	JSR Clockslide_100Minus12          ; Stall for 88 cycles.
TEST_NmiAndBrk_ConfirmNMI:             ;
	LDA <$52                           ; +3
	BNE TEST_NmiAndBrk_ConfirmBRK      ; +3 or +90
	                                   ; We have just confirmed the BRK did not happen, which means we need to add an additional 87 CPU cycles. (+1 because the branch here was not taken)
	JSR Clockslide_100Minus12          ; Stall for 88 cycles.
TEST_NmiAndBrk_ConfirmBRK:             ;
	                                   ; At this point, we have ran 194 cycles. (not including the NOP at the top of the loop)
	JSR DisableNMI                     ; 30 CPU cycles.
	LDX <$50                           ; +3, load X from the loop counter.
	CPX #$20                           ; +2, Check if X=20, in which case we're done here.
	BEQ TEST_NmiAndBrk_PostLoop        ; else, +2	
	CPY #0                             ;
	BNE FAIL_NmiAndBrk                 ;
	                                   ; If you count all the CPU cycles of the instructions in this loop, then we have exactly 29510 CPU cycles to get rid of in order to make this loop happen 1 ppu cycle later each iteration relative to vblank.
	JSR ClockslideFromWord             ;
	.word 29502                        ;	
	JSR EnableNMI                      ; 30 CPU cycles.
	LDA #0                             ; +2
	STA <$51                           ; +3
	STA <$52                           ; +3
	CLC                                ; +2
	JMP TEST_NmiAndBrk_Loop            ; +3 and loop.
	                                   ;
TEST_NmiAndBrk_PostLoop:               ;
	INC <ErrorCode                     ;
	
;;; Test 2 [NMI overlap BRK]: Check the answer key ;;;

	LDX #0                             ; Reset X to check the table.
TEST_NmiAndBrk_AnswerNMILoop:          ;
	LDA $500, X                        ; Read from the data in RAM
	CMP TEST_NmiAndBrk_AnswerNMI, X    ; Compare with the answer key.
	BNE TEST_NmiAndBrk_AnswerLoopOff   ; If it doesn't match the key, check if everything is off by one ppu cycle. A specific CPU/PPU clock alignment can do that. 
	INX                                ; X++
	CPX #$20                           ; Loop until X = $20
	BNE TEST_NmiAndBrk_AnswerNMILoop   ;
	LDX #0                             ; Reset X to check this next table.
TEST_NmiAndBrk_AnswerBRKLoop:          ;
	LDA $520, X                        ;
	CMP TEST_NmiAndBrk_AnswerBRK, X    ;
	BNE FAIL_NmiAndBrk                 ; If the first one was not off by one, and this one was, then that's a fail.
	INX                                ;
	CPX #$20                           ;
	BNE TEST_NmiAndBrk_AnswerBRKLoop   ;
	;; End Of Test ;;                  ;
	LDA #1                             ;
	RTS                                ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TEST_NmiAndBrk_AnswerLoopOff:          ;
	LDX #0                             ;
TEST_NmiAndBrk_AnswerNMILoopOff:       ;
	LDA $500, X                        ;
	CMP TEST_NmiAndBrk_AnswerNMI+1, X  ;
	BNE FAIL_NmiAndBrk                 ;
	INX                                ;
	CPX #$20                           ;
	BNE TEST_NmiAndBrk_AnswerNMILoopOff;
	LDX #0                             ;
TEST_NmiAndBrk_AnswerBRKLoopOff:       ;
	LDA $520, X                        ;
	CMP TEST_NmiAndBrk_AnswerBRK+1, X  ;
	BNE FAIL_NmiAndBrk                 ; If the first one was not off by one, and this one was, then that's a fail.
	INX                                ;
	CPX #$20                           ;
	BNE TEST_NmiAndBrk_AnswerBRKLoopOff;
	;; End Of Test ;;                  ;
	LDA #1                             ;
	RTS                                ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

FAIL_NmiAndBrk:
	JMP TEST_Fail	
	
TEST_NmiAndBrk_AnswerNMI:
	.byte $A4, $A4, $A4, $A4, $A4, $A4, $A4, $A4, $A4, $A4, $36, $36, $36, $36, $36, $36, $36, $36, $36, $36, $36, $36, $36, $36, $36, $26, $26, $26, $26, $26, $26, $26, $26
TEST_NmiAndBrk_AnswerBRK:
	.byte $36, $36, $36, $36, $36, $36, $36, $36, $36, $36, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $36, $36, $36, $36, $36, $36, $36, $36
	
TEST_NmiAndIrq_AnswerNMI:
	.byte $A4, $A4, $A4, $A4, $A4, $A4, $A4, $A4, $A4, $A4, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26
	.byte $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26

TEST_NmiAndIrq_AnswerIRQ:
	.byte $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	.byte $00, $00, $00, $00, $00, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26, $26

	;;;;;;;;;;;;;;;;;;;;;;;
	;;; NMI Overlap IRQ ;;;
	;;;;;;;;;;;;;;;;;;;;;;;	
TEST_NmiAndIrq:
	LDA #$09                           ; We want to write `ORA #$80` at the start of the NMI/BRK routines. This would set the CPU's Negative Flag, which we can see get pushed to the stack if the interrupts are spaced out.
	STA $600                           ; So we write to $600 and $700.
	STA $700                           ;
	LDA #$80                           ;
	STA $601                           ;
	STA $701                           ;
	LDA #$4C                           ; JMP opcode.
	STA $602                           ;
	STA $702                           ;
	LDA #Low(TEST_NmiAndIrq_IRQ)       ;
	STA $603                           ;
	LDA #High(TEST_NmiAndIrq_IRQ)      ; change the IRQ pointer.
	STA $604                           ;
	LDA #Low(TEST_NmiAndIrq_NMI)       ;
	STA $703                           ;
	LDA #High(TEST_NmiAndIrq_NMI)      ; change the NMI pointer.
	STA $704                           ;
	;;; Test 1 [NMI overlap IRQ]: What happens when the NMI runs during an IRQ? ;;;
	; This test is also about Interrupt Hijacking, but with an IRQ this time.
	; Here's how it works:
	; After an NMI or IRQ, read the value pushed to the stack, and store at $500,X or $520,X respectively.
	; Then just read all the values and compare with an answer key.
	;
	; We're going to need to count cycles for every instruction so we can line this up.
	; In an older form of this test, I re-synced to VBlank for every loop, and that resulted in this test taking around 11.5 seconds.
	; I would like this updated version of this test to *not* take that long, so we're only going to sync to VBlank once and then count cycles to make the NMI land at the right time each loop.
	JSR DMASync_50CyclesRemaining      ; Enable the DMC
	LDA #$8F                           ;
	STA $4010                          ; Enable the DMC IRQ
	SEI                                ; And prevent the IRQ from occurring.
	LDX #0                             ; Set X to zero for this upcoming loop.
	LDA #0                             ;
	JSR VblSync_Plus_A                 ; Sync the next instruction to scanline 241, dot 0. (This takes upwards of a third of a second.)
	                                   ; Rendering is already disabled.
	                                   ; The next NMI is in one frame. (and one ppu cycle... and then one and a half more cpu cycles.)
	LDA $2002                          ; +4 cycles, prevent the NMI from happening
	JSR ClockslideFromWord             ; Wait until the IRQ instruction would land just briefly before vblank.
	.word 29729                        ;
	JSR EnableNMI                      ; +25 cycles.
	CLC                                ; Set up the flags for the test.
	CLV                                ; Set up the flags for the test.
	LDA #0                             ; Set up the flags for the test.
TEST_NmiAndIrq_Loop:                   ; We intend to run 29780.66666667 CPU cycles per loop, pushing the NMI closer by 1 PPU cycle each loop.
	CLI                                ; Enable interrupts.
	NOP                                ; 2 cycles of padding.
	; The IRQ goes here.               ;
	SEI                                ;
	INC <$50                           ; +3 cycles, Address $50 is the loop counter.
	LDA <$51                           ; +3
	BNE TEST_NmiAndIrq_ConfirmNMI      ; +3 or +96
	                                   ; We have just confirmed the NMI did not happen, which means we need to add an additional 93 CPU cycles. (+1 because the branch here was not taken)
	JSR Clockslide_45                  ; Stall for 95 cycles.
	JSR Clockslide_50                  ;
TEST_NmiAndIrq_ConfirmNMI:             ;
	LDA <$52                           ; +3
	BNE TEST_NmiAndIrq_ConfirmIRQ      ; +3 or +96
	                                   ; We have just confirmed the IRQ did not happen, which means we need to add an additional 93 CPU cycles. (+1 because the branch here was not taken)
	JSR Clockslide_45                  ; Stall for 95 cycles.
	JSR Clockslide_50                  ;
TEST_NmiAndIrq_ConfirmIRQ:             ;
	JSR DisableNMI                     ; 30 CPU cycles.
	LDX <$50                           ; +3, load X from the loop counter.
	CPX #$40                           ; +2, Check if X=20, in which case we're done here.
	BEQ TEST_NmiAndIrq_PostLoop        ; else, +2	
	                                   ; If you count all the CPU cycles of the instructions in this loop, then we have exactly 29510 CPU cycles to get rid of in order to make this loop happen 1 ppu cycle later each iteration relative to vblank.
	JSR ClockslideFromWord             ;
	.word 29490                        ;	
	JSR EnableNMI                      ; 30 CPU cycles.
	LDA #0                             ; +2
	STA <$51                           ; +3
	STA <$52                           ; +3
	JMP TEST_NmiAndIrq_Loop            ; +3 and loop.
	                                   ;
TEST_NmiAndIrq_PostLoop:               ;
	LDX #0                             ; Reset X to check the table.
TEST_NmiAndIrq_AnswerNMILoop:          ;
	LDA $500, X                        ; Read from the data in RAM
	CMP TEST_NmiAndIrq_AnswerNMI, X    ; Compare with the answer key.
	BNE TEST_NmiAndIrq_AnswerLoopOff   ; If it doesn't match the key, check if everything is off by one ppu cycle. A specific CPU/PPU clock alignment can do that. 
	INX                                ; X++
	CPX #$40                           ; Loop until X = $40
	BNE TEST_NmiAndIrq_AnswerNMILoop   ;
	LDX #0                             ; Reset X to check this next table.
TEST_NmiAndIrq_AnswerIRQLoop:          ;
	LDA $540, X                        ;
	CMP TEST_NmiAndIrq_AnswerIRQ, X    ;
	BNE FAIL_NmiAndIrq                 ; If the first one was not off by one, and this one was, then that's a fail.
	INX                                ;
	CPX #$40                           ;
	BNE TEST_NmiAndIrq_AnswerIRQLoop   ;
	;; End Of Test ;;                  ;
	LDA #1                             ;
	RTS                                ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TEST_NmiAndIrq_AnswerLoopOff:          ;
	LDX #0                             ;
TEST_NmiAndIrq_AnswerNMILoopOff:       ;
	LDA $500, X                        ;
	CMP TEST_NmiAndIrq_AnswerNMI+1, X  ;
	BNE FAIL_NmiAndIrq                 ;
	INX                                ;
	CPX #$40                           ;
	BNE TEST_NmiAndIrq_AnswerNMILoopOff;
	LDX #0                             ;
TEST_NmiAndIrq_AnswerIRQLoopOff:       ;
	LDA $540, X                        ;
	CMP TEST_NmiAndIrq_AnswerIRQ+1, X  ;
	BNE FAIL_NmiAndIrq                 ; If the first one was not off by one, and this one was, then that's a fail.
	INX                                ;
	CPX #$40                           ;
	BNE TEST_NmiAndIrq_AnswerIRQLoopOff;
	;; End Of Test ;;                  ;
	LDA #1                             ;
	RTS                                ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

FAIL_NmiAndIrq:
	JMP TEST_Fail	


TEST_APU_Prep:
	SEI	; we don't want any interrupts occurring.
	LDA #$40
    STA $4017	; Disable the frame counter IRQ's
    LDA #$01
    STA $4015	; Enable pulse 1 channel.
    LDA #$10
    STA $4000	; Don't infinitely play pulse 1 channel. (and set the volume to be constantly the minimum.)
    LDA #$7f
    STA $4001	; Disable the sweep.
    LDA #$ff
    STA $4002	; Set Pulse 1's Timer Low to the maximum value.
	RTS
;;;;;;;

FAIL_APULengthCounter:
FAIL_AndDisableAudioChannels:
	; So uh- all tests now disable audio channels after the test ends, so this isn't really needed any more.
	; I have removed the STA $4015 business, but everything that already jumps here will still do that.
	JMP TEST_Fail

TEST_APULengthCounter:
	; Special thanks to blargg. I pretty much just copied all of their APU tests, with a few minor changes and additions here and there.
	JSR TEST_APU_Prep
	
	;;; Test 1 [APU Length Counter]: The pulse 1 channel isn't playing yet. ;;;
	LDA $4015
	BNE FAIL_APULengthCounter
	INC <ErrorCode

	;;; Test 2 [APU Length Counter]: Writing to $4003 will start playing audio. ;;;
	LDA #$18
	STA $4003
	LDA $4015
	CMP #1	; The pulse 1 channel should now be playing.
	BNE FAIL_APULengthCounter ; Otherwise, fail the test!
	INC <ErrorCode
	
	;;; Test 3 [APU Length Counter]: The audio will in-fact stop playing if we wait long enough. ;;;
	LDX #15
TEST_APULengthCounter_DelayQuarterSecondLoop:	; Let's wait for 15 frames. About 1/4th of a second.
	JSR Clockslide_29780
	DEX
	BNE TEST_APULengthCounter_DelayQuarterSecondLoop
	LDA $4015
	BNE FAIL_APULengthCounter ; The pulse 1 channel should no longer be playing.
	INC <ErrorCode

	;;; Test 4 [APU Length Counter]: Writing $80 to $4017 will immediately clock the Length Counter. ;;;
	LDA #0
	STA $4017 ; Reset the frame counter.
	LDA #$18
	STA $4003 ; Length = 2. (The upper 5 bits of a value written to $4003 sets the length counter from a value in a look-up-table.)
	; This Look-up-table is the focus of the Length Table test. But for now, let's just assume at least the length of 2 is emulated.
	LDA #$80
	STA $4017 ; Use the 5-step Frame Counter mode. Writing this value clocks the length counters, which now equals 1.
	STA $4017 ; This clocks it again, so it now equals zero. And just like that, the pulse 1 channel is no longer playing audio.
	LDA $4015
	BNE FAIL_APULengthCounter ; The pulse 1 channel should no longer be playing.
	INC <ErrorCode

	;;; Test 5 [APU Length Counter]: Writing $00 to $4017 will not clock the Length Counter. ;;;
	LDA #0
	STA $4017 ; Reset the frame counter.
	LDA #$18
	STA $4003 ; Length = 2.
	LDA #$00
	STA $4017 ; This doesn't clock the length counters.
	STA $4017 ; This doesn't clock the length counters.
	LDA $4015
	CMP #1
	BNE FAIL_APULengthCounter ; The pulse 1 channel should still be playing.
	INC <ErrorCode

	;;; Test 6 [APU Length Counter]: Disabling the audio channel will immediately clear the length counter to zero. ;;;
	LDA #$18
	STA $4003 ; Length = 2.
	LDA #0
	STA $4015 ; stop playing the pulse 1 channel.
	LDA #1
	STA $4015 ; enable the pulse 1 channel again.
	LDA $4015 ; The length counter was reset, so the pulse 1 channel isn't playing.
	BNE FAIL_APULengthCounter1
	INC <ErrorCode

	;;; Test 7 [APU Length Counter]: The length counter cannot be set when the channel is disabled. ;;;
	LDA #0
	STA $4015 ; stop playing the pulse 1 channel.
	LDA #$18
	STA $4003 ; Length would be 2, but the channel is disabled, so the length is 0.
	LDA #1
	STA $4015 ; enable the pulse 1 channel again.
	LDA $4015 ; The pulse 1 channel isn't playing.
	BNE FAIL_APULengthCounter1
	INC <ErrorCode
	
	;;; Test 8 [APU Length Counter]: If the channel is set to play infinitely, it won't clock the length counter. ;;;
	LDA #0
	STA $4017 ; Reset the frame counter.
	LDA #$18
	STA $4003 ; Length = 2.
	LDA #$30
	STA $4000 ; loop channel infinitely
	LDA #$80
	STA $4017 ; Attempt to clock the counter.
	STA $4017 ; This doesn't work since it's playing infinitely.
	LDA #$10
	STA $4000 ; stop looping channel infinitely. The counters should still be 2.
	LDA $4015
	CMP #1
	BNE FAIL_APULengthCounter1 ; The pulse 1 channel should still be playing.
	INC <ErrorCode
	
	;;; Test 9 [APU Length Counter]: If the channel is set to play infinitely, the length counter is left unchanged. ;;;
	; For the most part, I just copied what blargg did for this entire test.
	; I added an extra test here at the end, since I can imagine an emulator setting the length counter to be something like, $FF every APU cycle in which it's set to loop forever.
	; That's certainly *a way* to make it last forever, but it's not what actually happens, so let's test for that.
	LDA #0
	STA $4017 ; Reset the frame counter.
	LDA #$18
	STA $4003 ; Length = 2.
	LDA #$30
	STA $4000 ; loop channel infinitely
	LDA #$80
	STA $4017 ; Attempt to clock the counter.
	STA $4017 ; This doesn't work since it's playing infinitely.
	LDA #$10
	STA $4000 ; stop looping channel infinitely. The counters should still be 2.
	LDA #$80
	STA $4017 ; Attempt to clock the counter.
	STA $4017 ; It actually will work this time.
	LDA $4015
	BNE FAIL_APULengthCounter1 ; The pulse 1 channel should no longer be playing.

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_APULengthCounter1:
FAIL_APULengthTable:
	JMP FAIL_AndDisableAudioChannels
;;;;;;;;;;;;;;;;;
	
TEST_APULengthTable:
	;;; Test 1 [APU Length Table]: Does this emulator pass the APU Length Counter test? It's a pre-requisite. ;;;
	
	JSR TEST_APULengthCounter
	LDX #1
	STX <ErrorCode
	CMP #1
	BNE FAIL_APULengthTable
	INC <ErrorCode

	;;; Test 2 [APU Length Table]: What value was the length counter when we write 'n' to address $4003? ;;;
	; Just for clarification, this is actually "Test 2" through "Test X". They all use the same routine, but the error code is adjusted accordingly.
	LDX #0
TEST_APULengthTableLoop:
	TXA
	ASL A
	ASL A
	ASL A ; The upper five bits of A are now the iteration into this loop.
	PHA
	LDA #0
	STA $4017 ; Reset the frame counter.
	PLA
	STA $4003 ; Reset the length counter with the next value for the test.
	LDY #0
TEST_APULengthTable_UpdateCounterLoop:
	LDA #$80
	STA $4017 ; Clock the length counter.
	INY
	LDA $4015	; Check if pulse 1 is still playing.
	BNE TEST_APULengthTable_UpdateCounterLoop ; Loop until it stops.
	; And just like that, we know the value of the length Table, which is now stored in Y.
	TYA
	CMP TEST_APULengthTable_AnswerKey, X
	BNE FAIL_APULengthTable
	INC <ErrorCode
	INX
	CPX #32
	BNE TEST_APULengthTableLoop
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;
	
TEST_APULengthTable_AnswerKey:
	.byte 10, 254, 20, 2, 40, 4, 80, 6, 160, 8, 60, 10, 14, 12, 26, 14, 12, 16, 24, 18, 48, 20, 96, 22, 192, 24, 72, 26, 16, 28, 32, 30

FAIL_FrameCounterIRQ:
	LDA #$40
	STA $4017	; disable the IRQ flag.
	JMP TEST_Fail

TEST_FrameCounterIRQ:
	SEI
	;;; Test 1 [APU Frame Counter IRQ]: The IRQ flag is set when the APU Frame counter is in the 4-step mode, and the IRQ flag is enabled. ;;;
	LDA #$00	
	STA $4017	; 4-step mode, enable IRQ
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	LDA $4015
	BEQ FAIL_FrameCounterIRQ
	INC <ErrorCode

	;;; Test 2 [APU Frame Counter IRQ]: The IRQ flag is not set when the APU Frame counter is in the 4-step mode, and the IRQ flag is disabled. ;;;
	LDA #$40
	STA $4017	; 4-step mode, disable IRQ
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	LDA $4015
	BNE FAIL_FrameCounterIRQ
	INC <ErrorCode
	
	;;; Test 3 [APU Frame Counter IRQ]: The IRQ flag is not set when the APU Frame counter is in the 5-step mode, and the IRQ flag is enabled. ;;;
	LDA #$80
	STA $4017	; 5-step mode, enable IRQ (it doesn't happen in 5-step mode)
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	LDA $4015
	BNE FAIL_FrameCounterIRQ
	INC <ErrorCode
	
	;;; Test 4 [APU Frame Counter IRQ]: The IRQ flag is not set when the APU Frame counter is in the 5-step mode, and the IRQ flag is disabled. ;;;
	LDA #$C0
	STA $4017	; enable the frame counter IRQ, and use the 5-step mode.
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	LDA $4015
	BNE FAIL_FrameCounterIRQ
	INC <ErrorCode
	
	;;; Test 5 [APU Frame Counter IRQ]: Reading the IRQ flag clears the IRQ flag. ;;;
	LDA #$00	
	STA $4017	; 4-step mode, enable IRQ
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	LDA $4015 ; read it, clearing it
	LDA $4015 ; read it again, but it's already cleared.
	BNE FAIL_FrameCounterIRQ
	INC <ErrorCode
	
	;;; Test 6 [APU Frame Counter IRQ]: The IRQ flag should be cleared when the APU transitions from a "put" cycle to a "get" cycle.  ;;;
	LDA #$00	
	STA $4017	; 4-step mode, enable IRQ
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	JSR OAMDMAWithPage2 ; align with "get" cycle.
	LDA #0 ; (get), (put)
	LDX #0 ; (get), (put)
	; TODO: Shouldn't I make sure the SLO instruction works before running this?
	.byte $1F	; (get) : SLO Absolute, X 
	.word $4015 ; (put), (get), (put), (get), (put), (get) : This reads from $4015 twice!
	BNE FAIL_FrameCounterIRQ ; If SLO is properly emulated, you might see bit 7 set here (failing the test). The flag is actually cleared before the second read, so bit 7 should be 0.
	INC <ErrorCode
	
	;;; Test 7 [APU Frame Counter IRQ]: The IRQ flag should not be cleared when the APU transitions from a "get" cycle to a "put" cycle. ;;;
	; If you are reading this, then you probably passed test 6 and failed test 7.
	; This was a brand new discovery as of writing this ROM, so I expect most emulators to fail this.
	;
	; When reading from $4015, bit 6 will be cleared. This is known behavior (and the focus of test 5)
	; However, bit 6 will not be cleared until the next "get" cycle.
	; For instance here's what happened during test 6:
	; (get) [Read Opcode: $1F]
	; (put) [Read Operand: $15]
	; (get) [Read Operand: $40]
	; (put) [Read $4015] (this is a put cycle, so afterwards, as the APU transitions into a get cycle, clear bit 6 of 4015)
	; (get) [Read $4015] (bit 6 was just cleared before the read.)
	;
	; And here's what will happen in this test:
	; (put) [Read Opcode: $1F]
	; (get) [Read Operand: $15]
	; (put) [Read Operand: $40]
	; (get) [Read $4015] (this is a get cycle. The APU will not clear bit 6 of 4015 until after the next cycle.)
	; (put) [Read $4015] (bit 6 was still set when this was read. After this cycle, as the APU transitions into a get cycle, we clear bit 6 of $4015.)
	;
	; And of course, in the event of a regular non-double-read, $4015 will still only clear bit 6 on the next get cycle,
	; so you probably want to clear bit 6 inside the APU cycle code of your emulator, and not in your "read $4015" code.
	; I suggest making a flag for "we are clearing bit 6 on the next APU get cycle" to be set inside the "read $4015" code.
	
	LDA #$00	
	STA $4017	; 4-step mode, enable IRQ
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	JSR OAMDMAWithPage2 ; align with "get" cycle.
	LDA <$00  ; (get), (put), (get)
	LDA #0    ; (put), (get)
	LDX #0    ; (put), (get)
	.byte $1F ; (put) : SLO Absolute, X 
	.word $4015;(get), (put), (get), (put), (get), (put) This reads from $4015 twice!
	BEQ FAIL_FrameCounterIRQ2 ; If SLO is properly emulated, bit 7 will be set if you passed the test. The frame counter interrupt flag gets cleared after the second read in this case.
	INC <ErrorCode

	;;; Test 8 [APU Frame Counter IRQ]: Changing the Frame Counter to 5-step mode after the flag was set does not clear the flag. ;;;
	LDA #$00	
	STA $4017 ; 4-step mode, enable IRQ
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	LDA #$80
	STA $4017 ; 5-step mode, enable IRQ
	LDA $4015 ; read the IRQ flag, which will still be set.
	BEQ FAIL_FrameCounterIRQ2
	INC <ErrorCode
	
	;;; Test 9 [APU Frame Counter IRQ]: Disabling the IRQ flag will clear the IRQ flag. ;;;
	LDA #$00	
	STA $4017	; 4-step mode, enable IRQ
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	LDA #$40
	STA $4017 ; clear the IRQ flag.
	LDA $4015 ; read the IRQ flag, which will no longer be set.
	BNE FAIL_FrameCounterIRQ2
	INC <ErrorCode
	
	;;; Test A [APU Frame Counter IRQ]: Test the timing of the IRQ flag. (see if it's set too early) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync CPU with "get" cycle
	LDA #$40  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, clear IRQ flag 
	LDA #$00  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, enable IRQ. (The CPU was on "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.) 
	; the flag should be enabled in 29830 CPU cycles.
	; So let's stall for 29826 cycles, and read $4015 to see if the flag was set. That should be 1 cycle too early.
	JSR ClockslideFromWord
	.word 29826
	LDA $4015 ; If the flag *is* set, it was set too early, so you fail the test.
	BNE FAIL_FrameCounterIRQ2
	INC <ErrorCode
	BNE TEST_FrameCounterIRQ_Continue
	
FAIL_FrameCounterIRQ2:
	LDA #$40
	STA $4017	; disable the IRQ flag.
	JMP TEST_Fail
	
TEST_FrameCounterIRQ_Continue:
	;;; Test B [APU Frame Counter IRQ]: Test the timing of the IRQ flag. (see if it's set on the right CPU cycle) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync CPU with "get" cycle
	LDA #$40  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, clear IRQ flag 
	LDA #$00  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, enable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	; the flag should be enabled in 29830 CPU cycles.
	; So let's stall for 29827 cycles, and read $4015 to see if the flag was set. That should be 1 cycle too early.
	JSR ClockslideFromWord
	.word 29827
	LDA $4015 ; If the flag is *not* set, it was set too late, so you fail the test.
	BEQ FAIL_FrameCounterIRQ2
	INC <ErrorCode

	;;; Test C [APU Frame Counter IRQ]: Test the timing of the IRQ flag. (If the write occurs on a "get" CPU cycle, the IRQ is delayed by 1 CPU cycle) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync CPU with "get" cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag
	LDA #$00  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get), 4-step mode, enable IRQ (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	; the flag should be enabled in 29831 CPU cycles.
	; So let's stall for 29827 cycles, and read $4015 to see if the flag was set. That should be 1 cycle too early.
	JSR ClockslideFromWord
	.word 29827
	LDA $4015 ; If the flag *is* set, it was set too early, so you fail the test.
	BNE FAIL_FrameCounterIRQ2
	INC <ErrorCode

	;;; Test D [APU Frame Counter IRQ]: Test the timing of the IRQ flag. (see if it's set on the correct cycle) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag
	LDA #$00  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, enable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	; the flag should be enabled in 29831 CPU cycles.
	; So let's stall for 29828 cycles, and read $4015 to see if the flag was set. That should be *the* cycle it gets set.
	JSR ClockslideFromWord
	.word 29828
	LDA $4015 ; If the flag is *not* set, it was set too late, so you fail the test.
	BEQ FAIL_FrameCounterIRQ2
	INC <ErrorCode

	;;; Test E [APU Frame Counter IRQ]: Reading $4015 on the same cycle the IRQ flag is set, will not clear the IRQ flag (it gets set again on the following 2 CPU cycles) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag
	LDA #$00  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, enable IRQ (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	JSR ClockslideFromWord
	.word 29827
	LDA $4015 ; Read on the same cycle the IRQ flag is set.
	LDA $4015 ; Read again! But it won't be cleared, since the IRQ flag gets set again.
	BEQ FAIL_FrameCounterIRQ3
	INC <ErrorCode
	
	;;; Test F [APU Frame Counter IRQ]: Reading $4015 on the cycle after the IRQ flag is set, will not clear the IRQ flag (it gets set again on the following CPU cycle) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag
	LDA #$00  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, enable IRQ (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	JSR ClockslideFromWord
	.word 29828
	LDA $4015 ; Read on the same cycle the IRQ flag is set.
	LDA $4015 ; Read again! But it won't be cleared, since the IRQ flag gets set again.
	BEQ FAIL_FrameCounterIRQ3
	INC <ErrorCode
	
	;;; Test G [APU Frame Counter IRQ]: Reading $4015 2 cycles after the IRQ flag is set, will not clear the IRQ flag (it gets set again on this CPU cycle) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag
	LDA #$00  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, enable IRQ (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	JSR ClockslideFromWord
	.word 29829
	LDA $4015 ; Read on the same cycle the IRQ flag is set.
	LDA $4015 ; Read again! But it won't be cleared, since the IRQ flag gets set again.
	BEQ FAIL_FrameCounterIRQ3
	INC <ErrorCode
	
	;;; Test H [APU Frame Counter IRQ]: Reading $4015 3 cycles after the IRQ flag is set, will clear the IRQ flag (it does not get set again on this CPU cycle) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag
	LDA #$00  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, enable IRQ (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	JSR ClockslideFromWord
	.word 29830
	LDA $4015 ; Read on the same cycle the IRQ flag is set.
	LDA $4015 ; Read again! But it will be cleared.
	BNE FAIL_FrameCounterIRQ3
	INC <ErrorCode
	BNE TEST_FrameCounterIRQ_Continue2
		
FAIL_FrameCounterIRQ3:
	LDA #$40
	STA $4017	; disable the IRQ flag.
	JMP TEST_Fail
	
TEST_FrameCounterIRQ_Continue2:
	;;; Test I [APU Frame Counter IRQ]: Despite the "Suppress Frame Counter Interrupts flag" being set, the frame counter interrupt flag *will be set* for 2 CPU cycles. (this is timed 1 cycle too early) ;;;
	; This is a fairly recent discovery as of writing this test, so I'm expecting some emulators to fail this one.
	; Let me break this down:
	; 29828 Cycles after frame counter reset: $4015.6 is set to 1.
	; 29829 Cycles after frame counter reset: $4015.6 is set to 1. (The IRQ Level detector is only pulled low if the "Suppress Frame Counter Interrupts flag" is false)
	; 29830 Cycles after frame counter reset: $4015.6 is set according to the "Suppress Frame Counter Interrupts flag". (The IRQ Level detector is only pulled low if the "Suppress Frame Counter Interrupts flag" is false)
	;
	; The following 4 tests will check 29827, 29828, 29829, and 29830 cycles after resetting the frame counter, and the test after that will verify that the IRQ level detector is not pulled low. (An IRQ did not happen)
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	; the flag should be enabled in 29831 CPU cycles.
	; So let's stall for 29827 cycles, and read $4015 to see if the flag was set. That should be *the* cycle it gets set.
	JSR ClockslideFromWord
	.word 29827
	LDA $4015
	AND #$40
	BNE FAIL_FrameCounterIRQ3
	INC <ErrorCode

	;;; Test J [APU Frame Counter IRQ]: Despite the "Suppress Frame Counter Interrupts" flag being set, the frame counter interrupt flag *will be set* for 2 CPU cycles. (It happens on this cycle) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	; the flag should be enabled in 29831 CPU cycles.
	; So let's stall for 29828 cycles, and read $4015 to see if the flag was set. That should be *the* cycle it gets set.
	JSR ClockslideFromWord
	.word 29828
	LDA $4015
	AND #$40
	BEQ FAIL_FrameCounterIRQ3
	INC <ErrorCode

	;;; Test K [APU Frame Counter IRQ]: Despite the "Suppress Frame Counter Interrupts" flag being set, the frame counter interrupt flag *will be set* for 2 CPU cycles. (It happens on this cycle too) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	; the flag should be enabled in 29831 CPU cycles.
	; So let's stall for 29829 cycles, and read $4015 to see if the flag was set. That should be *the* cycle it gets set.
	JSR ClockslideFromWord
	.word 29829
	LDA $4015
	AND #$40
	BEQ FAIL_FrameCounterIRQ4
	INC <ErrorCode

	;;; Test L [APU Frame Counter IRQ]:  Despite the "Suppress Frame Counter Interrupts" flag being set, the frame counter interrupt flag *will be set* for 2 CPU cycles. (It does not happen on this cycle) ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	; the flag should be enabled in 29831 CPU cycles.
	; So let's stall for 29830 cycles, and read $4015 to see if the flag was set. That should be *the* cycle it gets set.
	JSR ClockslideFromWord
	.word 29830
	LDA $4015
	AND #$40
	BNE FAIL_FrameCounterIRQ4
	INC <ErrorCode

	;;; Test M [APU Frame Counter IRQ]: Despite the frame counter interrupt flag being set for those two cycles, an IRQ will not occur even if the CPU I flag is clear. ;;;
	JSR TEST_IFlagLatency_IRQPrep
	; This test is only reliable if the Interrupt Flag Latency test passes.
	JSR WaitForVBlank
	LDX #$5A
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$40  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	; the flag should be enabled in 29831 CPU cycles.
	; So let's stall for 29828 cycles, and read $4015 to see if the flag was set. That should be *the* cycle it gets set.
	JSR ClockslideFromWord
	.word 29827
	CLI
	SEI	;[Read Opcode] [Poll for interrupts, and Dummy Read cycle]
	LDA <$50
	CMP #$5A
	BEQ FAIL_FrameCounterIRQ4
	INC <ErrorCode

	;;; Test N [APU Frame Counter IRQ]: If the CPU's I flag is clear, when exactly does the IRQ occur? ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$00  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	; the IRQ should occur in 29834 CPU cycles.
	JSR ClockslideFromWord
	.word 29824
	CLI
	LDX #0
	INX
	INX
	INX
	INX
	LDA <$50
	CMP #3
	BNE FAIL_FrameCounterIRQ4
	INC <ErrorCode
	BNE TEST_FrameCounterIRQ_Continue3
	
FAIL_FrameCounterIRQ4:
	JMP FAIL_AndDisableAudioChannels

TEST_FrameCounterIRQ_Continue3:
	;;; Test O [APU Frame Counter IRQ]: If the CPU's I flag is clear, when exactly does the IRQ occur? ;;;
	JSR WaitForVBlank
	JSR OAMDMAWithPage2 ; sync with "get" CPU cycle
	LDA <$00  ; (get), (put), (get)
	LDA #$00  ; (put), (get)
	STA $4017 ; (put), (get), (put), (get) : 4-step mode, clear IRQ flag (The CPU was on a "get" cycle when writing that, so the frame counter is reset in 4 CPU cycles.)
	; the IRQ should occur in 29833 CPU cycles.
	JSR ClockslideFromWord
	.word 29825
	CLI
	LDX #0
	INX
	INX
	INX
	INX
	LDA <$50
	CMP #2
	BNE FAIL_FrameCounterIRQ4


	;; END OF TEST ;;
	SEI
	LDA #1
	RTS
;;;;;;;

FAIL_FrameCounter4Step:
	JMP FAIL_AndDisableAudioChannels
;;;;;;;;;;;;;;;;;

TEST_FrameCounter4Step:
	JSR TEST_APU_Prep
	;;; Test 1 [APU Frame Counter 4-Step Mode]: Verify the timing of the first clock (read 1 cycle early. It's still going) ;;;
	JSR OAMDMAWithPage2
	; CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$18  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 2.
	LDA #$80  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Manually clock the pulse 1 length counter.
	LDA #$40  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	NOP  ; stall for frame counter to be reset.
	; Okay, the first time the length counters get clocked is in 14913 CPU cycles.
	JSR ClockslideFromWord
	.word 14900 ; 13 cycles to go.
	NOP ; 11 cycles to go
	NOP ; 9 cycles to go
	NOP ; 7 cycles to go
	LDA <$00 ; 4 cycles
	LDA $4015 ; the pulse channel should still be playing for 1 more cycle.
	BEQ FAIL_FrameCounter4Step
	INC <ErrorCode
	
	;;; Test 2 [APU Frame Counter 4-Step Mode]: Verify the timing of the first clock  (Read the cycle it stops);;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$18  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 2.
	LDA #$80  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Manually clock the pulse 1 length counter.
	LDA #$40  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	NOP  ; stall for frame counter to be reset.
	; Okay, the first time the length counters get clocked is in 14913 CPU cycles.
	JSR ClockslideFromWord
	.word 14900 ; 13 cycles to go.
	NOP ; 11 cycles to go
	NOP ; 9 cycles to go
	NOP ; 7 cycles to go
	NOP ; 5 cycles to go
	NOP ; 3 cycles to go
	LDA $4015 ; the pulse channel should have stopped just before you read.
	BNE FAIL_FrameCounter4Step
	INC <ErrorCode
	
	;;; Test 3 [APU Frame Counter 4-Step Mode]: Verify the timing of the second clock while not inhibiting Frame Counter IRQs (read 1 cycle early. It's still going) ;;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #$18  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Set the length to 2. We don't need to manually clock this one, as we're checking the timing of the 2nd clock.
	LDA #$40  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	NOP  ; stall for frame counter to be reset.
	; Okay, the second time the length counters get clocked is in 29829 CPU cycles.
	JSR ClockslideFromWord
	.word 29820 ; 9 cycle to go
	NOP ; 7 cycles to go
	LDA <$00  ; 4 cycles to go
	LDA $4015 ; the pulse channel should still be playing for 1 more cycle.
	AND #$01  ; If you passed the Frame Counter IRQ test, bit 6 of $4015 should be set here, so it's very important we run AND #1
	BEQ FAIL_FrameCounter4Step
	INC <ErrorCode
	
	;;; Test 4 [APU Frame Counter 4-Step Mode]: Verify the timing of the second clock while not inhibiting Frame Counter IRQs (Read the cycle it stops) ;;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #$18  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Set the length to 2. We don't need to manually clock this one, as we're checking the timing of the 2nd clock.
	LDA #$40  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	NOP  ; stall for frame counter to be reset.
	; Okay, the second time the length counters get clocked is in 29829 CPU cycles.
	JSR ClockslideFromWord
	.word 29820 ; 9 cycles to go
	NOP ; 7 cycles to go
	NOP ; 5 cycles to go
	NOP ; 3 cycles to go
	LDA $4015; the pulse channel should have stopped just before you read.
	AND #$01 ; If you passed the Frame Counter IRQ test, bit 6 of $4015 should be set here, so it's very important we run AND #1
	BNE FAIL_FrameCounter4Step2
	INC <ErrorCode
	
	;;; Test 5 [APU Frame Counter 4-Step Mode]: Verify the timing of the third clock (read 1 cycle early. It's still going) ;;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$28  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 4.
	LDA #$80  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Manually clock the pulse 1 length counter.
	LDA #$40  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	NOP  ; stall for frame counter to be reset.
	; Okay, the third time the length counters get clocked is in 44743 CPU cycles.
	JSR ClockslideFromWord
	.word 44730 ; 13 cycles to go.
	NOP ; 11 cycles to go
	NOP ; 9 cycles to go
	NOP ; 7  cycles to go
	LDA <$00 ; 4  cycles to go
	LDA $4015 ; the pulse channel should still be playing for 1 more cycle.
	BEQ FAIL_FrameCounter4Step2
	INC <ErrorCode	
	
	;;; Test 6 [APU Frame Counter 4-Step Mode]: Verify the timing of the third clock  (Read the cycle it stops) ;;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$28  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 4.
	LDA #$80  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Manually clock the pulse 1 length counter.
	LDA #$40  ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : 4-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	NOP  ; stall for frame counter to be reset.
	; Okay, the third time the length counters get clocked is in 44743 CPU cycles.
	JSR ClockslideFromWord
	.word 44730 ; 13 cycles to go.
	NOP ; 11 cycles to go
	NOP ; 9 cycles to go
	NOP ; 7 cycles to go
	NOP ; 5 cycles to go
	NOP ; 3 cycles to go
	LDA $4015 ; the pulse channel should have stopped just before you read.
	BNE FAIL_FrameCounter4Step2	
	INC <ErrorCode	
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;
	
FAIL_FrameCounter4Step2:
	JMP FAIL_AndDisableAudioChannels

FAIL_FrameCounter5Step:
	JMP FAIL_AndDisableAudioChannels
;;;;;;;;;;;;;;;;;

TEST_FrameCounter5Step:
	JSR TEST_APU_Prep
	;;; Test 1 [APU Frame Counter 5-Step Mode]: Verify the timing of the first clock (read 1 cycle early. It's still going) ;;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$18  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 2.
	LDA #$80  ; (get), (put)               : This upcoming write will clock it once, then we just need to wait for the second clock.
	STA $4017 ; (get), (put), (get), (put) : 5-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	LDA <$00  ; stall for 3 CPU cycles.
	; Okay, the first time the length counters get clocked is in 14912 CPU cycles.
	JSR ClockslideFromWord
	.word 14900 ; 12 cycles to go.
	NOP ; 10 cycles to go
	NOP ; 8 cycles to go
	NOP ; 6 cycles to go
	NOP ; 4 cycles
	LDA $4015 ; the pulse channel should still be playing for 1 more cycle.
	BEQ FAIL_FrameCounter5Step
	INC <ErrorCode
	
	;;; Test 2 [APU Frame Counter 5-Step Mode]: Verify the timing of the first clock  (Read the cycle it stops);;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$18  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 2.
	LDA #$80  ; (get), (put)               : This upcoming write will clock it once, then we just need to wait for the second clock.
	STA $4017 ; (get), (put), (get), (put) : 5-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	LDA <$00  ; stall for 3 CPU cycles.
	; Okay, the first time the length counters get clocked is in 14912 CPU cycles.
	JSR ClockslideFromWord
	.word 14900 ; 12 cycles to go.
	NOP ; 10 cycles to go
	NOP ; 8 cycles to go
	NOP ; 6 cycles to go
	LDA <$00 ; 3 cycle to go
	LDA $4015 ; the pulse channel should have stopped just before you read.
	BNE FAIL_FrameCounter5Step
	INC <ErrorCode
	
	;;; Test 3 [APU Frame Counter 5-Step Mode]: Verify the timing of the second clock (read 1 cycle early. It's still going) ;;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$28  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 4.
	LDA #$80  ; (get), (put)               : This upcoming write will clock it once, then we just need to wait for the second clock.
	STA $4017 ; (get), (put), (get), (put) : clock it an extra time.
	STA $4017 ; (get), (put), (get), (put) : 5-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	LDA <$00  ; stall for 3 CPU cycles.
	; Okay, the second time the length counters get clocked is in 37280 CPU cycles.
	JSR ClockslideFromWord
	.word 37270 ; 10 cycles to go.
	NOP ; 8 cycles to go
	NOP ; 6 cycles to go
	NOP ; 4 cycles
	LDA $4015 ; the pulse channel should still be playing for 1 more cycle.
	BEQ FAIL_FrameCounter5Step
	INC <ErrorCode
	
	;;; Test 4 [APU Frame Counter 5-Step Mode]: Verify the timing of the second clock  (Read the cycle it stops);;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$28  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 4.
	LDA #$80  ; (get), (put)               : This upcoming write will clock it once, then we just need to wait for the second clock.
	STA $4017 ; (get), (put), (get), (put) : clock it an extra time.
	STA $4017 ; (get), (put), (get), (put) : 5-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	LDA <$00  ; stall for 3 CPU cycles.
	; Okay, the second time the length counters get clocked is in 37280 CPU cycles.
	JSR ClockslideFromWord
	.word 37270 ; 10 cycles to go.
	NOP ; 8 cycles to go
	NOP ; 6 cycles to go
	LDA <$00 ; 3 cycle to go
	LDA $4015 ; the pulse channel should have stopped just before you read.
	BNE FAIL_FrameCounter5Step2
	INC <ErrorCode
	
	;;; Test 5 [APU Frame Counter 5-Step Mode]: Verify the timing of the third clock (read 1 cycle early. It's still going) ;;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$28  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 4.
	LDA #$80  ; (get), (put)               : This upcoming write will clock it once, then we just need to wait for the second clock.
	STA $4017 ; (get), (put), (get), (put) : 5-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	LDA <$00  ; stall for 3 CPU cycles.
	; Okay, the third time the length counters get clocked is in 52194 CPU cycles.
	JSR ClockslideFromWord
	.word 52180 ; 14 cycles to go.
	NOP ; 12 cycles to go
	NOP ; 10 cycles to go
	NOP ; 8 cycles to go
	NOP ; 6 cycles to go
	LDA $4015 ; the pulse channel should still be playing for 1 more cycle.
	BEQ FAIL_FrameCounter5Step2
	INC <ErrorCode
	
	;;; Test 6 [APU Frame Counter 5-Step Mode]: Verify the timing of the third clock  (Read the cycle it stops);;;
	JSR OAMDMAWithPage2
	;CPU is synced with "get" CPU cycle
	LDA #0    ; (get), (put)
	STA $4017 ; (get), (put), (get), (put) : Reset the frame counter.
	LDA #$28  ; (get), (put)
	STA $4003 ; (get), (put), (get), (put) : Length = 4.
	LDA #$80  ; (get), (put)               : This upcoming write will clock it once, then we just need to wait for the second clock.
	STA $4017 ; (get), (put), (get), (put) : 5-step mode, disable IRQ (The CPU was on a "put" cycle when writing that, so the frame counter is reset in 3 CPU cycles.)
	LDA <$00  ; stall for 3 CPU cycles.
	; Okay, the third time the length counters get clocked is in 52194 CPU cycles.
	JSR ClockslideFromWord
	.word 52180 ; 14 cycles to go.
	NOP ; 12 cycles to go
	NOP ; 10 cycles to go
	NOP ; 8 cycles to go
	NOP ; 6 cycles to go
	LDA <$00 ; 3 cycle to go
	LDA $4015 ; the pulse channel should have stopped just before you read.
	BNE FAIL_FrameCounter5Step2

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_FrameCounter5Step2:
FAIL_DeltaModulationChannel:
	JMP FAIL_AndDisableAudioChannels
;;;;;;;;;;;;;;;;;

TEST_DeltaModulationChannel:
	
	; Special thanks to blargg, as I am pretty much just going to copy the test they wrote in 2005.
	LDA #$00
	STA $4012 ; Sample address $C000.
	LDA #1
	STA $4013 ; length of #1 * 16 + 1 = 17 bytes.
	LDA #$0F
	STA $4010 ; Fastest sample rate.
	JSR Clockslide_4000
	;;; Test 1 [APU Delta Modulation Channel]: Verify the DMC works ;;;
	; In other words, if the DMC is playing audio, bit 4 of address $4015 will be set.
	LDA #$10
	STA $4015
	JSR Clockslide_4320
	LDA $4015	; the DMC should be playing by now.
	AND #$10
	BEQ FAIL_DeltaModulationChannel	; If bit 4 is not set, then fail the test.
	JSR Clockslide_4320

	LDA $4015	; the DMC should have stopped by now.
	AND #$10
	BNE FAIL_DeltaModulationChannel	; If bit 4 is still set, then fail the test.
	INC <ErrorCode
	
	;;; Test 2 [APU Delta Modulation Channel]: Restarting the DMC should re-load the sample length. ;;;
	LDA #$10
	STA $4015
	JSR Clockslide_4320 ; as we have established, the DMC is now playing.
	LDA #$00
	STA $4015
	LDA #$10
	STA $4015	; Restart the DMC! (The sample length should be reset to 17)
	JSR Clockslide_4320
	LDA $4015	; the DMC should still be playing.
	AND #$10
	BEQ FAIL_DeltaModulationChannel	; If bit 4 is not set (the sample ended), then fail the test.
	JSR ClockslideFromWord
	.word 4320
	LDA $4015	; the DMC should have stopped by now.
	AND #$10
	BNE FAIL_DeltaModulationChannel	; If bit 4 is still set, then fail the test.
	INC <ErrorCode

	;;; Test 3 [APU Delta Modulation Channel]: Writing $10 to $4015 should start playing a new sample if the previous one ended. ;;;
	LDA #$10
	STA $4015
	JSR ClockslideFromWord
	.word 8640	; wait for sample to end.
	STA $4015	; write $10 to $4015 again.
	JSR Clockslide_4320
	LDA $4015	; the DMC should be playing.
	AND #$10
FAIL_DeltaModulationChannel_BEQ:
	BEQ FAIL_DeltaModulationChannel
	INC <ErrorCode
	JSR Clockslide_4320
	
	;;; Test 4 [APU Delta Modulation Channel]: Writing $10 to $4015 while a sample is currently playing shouldn't affect anything. ;;;
	; Keep in mind, in test 2 we disabled the DMC before writing $10, so the sample was no longer playing in that situation. We're not going to disable it in this test.
	LDA #$10
	STA $4015
	JSR Clockslide_4320 ; as we have established, the DMC is now playing.
	STA $4015	; Write $10 to $4015 again, while the sample is still playing. Nothing changes, don't reload the length or anything.
	LDA $4015	; the DMC should still be playing.
	AND #$10
	BEQ FAIL_DeltaModulationChannel_BEQ
	JSR Clockslide_4320
	LDA $4015	; the DMC should have stopped by now.
	AND #$10
	BNE FAIL_DeltaModulationChannel2
	INC <ErrorCode
	
	;;; Test 5 [APU Delta Modulation Channel]: Writing $00 to $4015 will immediately stop the sample. ;;;
	LDA #$10
	STA $4015
	JSR Clockslide_4320 ; as we have established, the DMC is now playing.
	LDA #0
	STA $4015	; Write $10 to $4015 again, while the sample is still playing. Nothing changes, don't reload the length or anything.
	LDA $4015	; the DMC should have stopped
	AND #$10
	BNE FAIL_DeltaModulationChannel2
	INC <ErrorCode

	;;; Test 6 [APU Delta Modulation Channel]: Writing to $4013 doesn't change the sample length of the currently playing sample. ;;;
	LDA #$10
	STA $4015	; start the sample.
	LDA #2
	STA $4013	; 33 byte sample.	
	JSR ClockslideFromWord
	.word 8640
	LDA $4015	; the DMC should have stopped by now.
	AND #$10
	BNE FAIL_DeltaModulationChannel2
	; but now the length is 33.
	LDA #$10
	STA $4015
	LDA #1
	STA $4013	; set the sample size back to 17.
	JSR ClockslideFromWord
	.word 12960
	LDA $4015	; the DMC should still be playing.
	AND #$10
	BEQ FAIL_DeltaModulationChannel2
	JSR Clockslide_4320
	LDA $4015	; the DMC should have stopped by now.
	AND #$10
	BNE FAIL_DeltaModulationChannel2
	INC <ErrorCode

	;;; Test 7 [APU Delta Modulation Channel]: The DMC IRQ Flag should not be set when disabled. ;;;
	; Friendly reminder that in the prep before test 1, we run:
	; LDA #$0F
	; STA $4010
	; which, in addition to using the fastest sample rate, disables the DMC IRQ.
	LDA #$10
	STA $4015 ; start sample.
	JSR ClockslideFromWord
	.word 8640 ; wait for sample to end.
	LDA $4015 ; Bit 7 (which sets the Negative flag) is set if the DMC IRQ flag is set.
	BMI FAIL_DeltaModulationChannel2	; in this case, it should not be set.
	INC <ErrorCode

	;;; Test 8 [APU Delta Modulation Channel]: The DMC IRQ Flag should be set when enabled, and a sample ends. ;;;
	SEI			; prevent IRQs from actually interrupting the CPU.
	LDA #$8F	; enable the IRQ (and continue using the fastest rate)
	STA $4010
	LDA #$10
	STA $4015 ; start sample.
	JSR ClockslideFromWord
	.word 8640 ; wait for sample to end.
	LDA $4015 ; Bit 7 (which sets the Negative flag) is set if the DMC IRQ flag is set.
	BPL FAIL_DeltaModulationChannel2	; in this case, it should be set.
	INC <ErrorCode
	BNE FAIL_DeltaModulationChannelContinue ; branch around the fail condition.

FAIL_DeltaModulationChannel2:
	JMP FAIL_AndDisableAudioChannels

FAIL_DeltaModulationChannelContinue:
	;;; Test 9 [APU Delta Modulation Channel]: Reading $4015 does not clear the IRQ flag. ;;;
	LDA $4015 ; Bit 7 should still be set.
	BPL FAIL_DeltaModulationChannel2
	INC <ErrorCode

	;;; Test A [APU Delta Modulation Channel]: Writing to $4015 does clear the IRQ flag. ;;;
	LDA #$10  ; Demonstrated by writing $10, but writing a zero will also clear the IRQ flag.
	STA $4015
	LDA $4015
	BMI FAIL_DeltaModulationChannel2
	LDA #$0
	STA $4015
	INC <ErrorCode

	;;; Test B [APU Delta Modulation Channel]: Disabling the IRQ flag clears the IRQ flag. ;;;
	LDA #$10
	STA $4015 ; start sample.
	JSR ClockslideFromWord
	.word 8640 ; wait for sample to end.
	; As we have established in test 8, the IRQ flag is currently enabled.
	LDA #$0F
	STA $4010	; disable the IRQ flag.
	LDA $4015
	BMI FAIL_DeltaModulationChannel2
	INC <ErrorCode

	;;; Test C [APU Delta Modulation Channel]: Looping samples should loop. ;;;
	; In other words, bit 4 of address $4015 will be set until you force the sample to stop.
	LDA #$4F	; loop! (and the fastest sample rate)
	STA $4010
	LDA #$10
	STA $4015
	JSR Clockslide_50000 ; wait for a fairly long amount of time.
	LDA $4015
	AND #$10
	BEQ FAIL_DeltaModulationChannel2 ; it should still be playing, since it loops.
	LDA #$00
	STA $4015	; stopping the DMC should still stop the looping sample.
	; You might fail this test if you are waiting 2 or 3 CPU cycles to disable the DMC Channel.
	LDA $4015
	AND #$10
	BNE FAIL_DeltaModulationChannel2
	INC <ErrorCode

	;;; Test D [APU Delta Modulation Channel]: Looping samples should not set the IRQ flag when they loop. ;;;
	LDA #$CF	; loop + enable IRQ flag! (and the fastest sample rate)
	STA $4010
	LDA #$10
	STA $4015
	JSR Clockslide_50000 ; wait for a fairly long amount of time.
	LDA $4015
	BMI FAIL_DeltaModulationChannel2 ; The IRQ flag is not set on looping samples.
	STA $4015
	LDA $4015	; Even if the sample is force-stopped, the IRQ flag is not set.
	BMI FAIL_DeltaModulationChannel2
	INC <ErrorCode

	;;; Test E [APU Delta Modulation Channel]: Clearing the looping flag and then setting it again should keep the sample looping. ;;;
	LDA #$10
	STA $4015
	JSR ClockslideFromWord
	.word 26352
	LDA #$8F	; Disable loop
	STA $4010
	LDA #$CF
	STA $4010	; enable loop again
	JSR Clockslide_50000 ; wait for a fairly long amount of time.
	LDA $4015
	AND #$10
	BEQ FAIL_DeltaModulationChannel3 ; it should still be playing.
	LDA #$00
	STA $4015
	INC <ErrorCode

	;;; Test F [APU Delta Modulation Channel]: Clearing the looping flag will not immediately end the sample. The sample will then play for it's remaining bytes. ;;;
	LDA #$10
	STA $4015
	JSR ClockslideFromWord
	.word 26352
	LDA #$8F	; Disable loop
	STA $4010
	LDA $4015
	BMI FAIL_DeltaModulationChannel3 ; The IRQ flag should not have been set.
	AND #$10
	BEQ FAIL_DeltaModulationChannel3 ; it should still be playing.
	JSR Clockslide_4320
	LDA $4015	; the DMC should have stopped by now.
	BPL FAIL_DeltaModulationChannel3 ; The IRQ flag should have been set.
	AND #$10
	BNE FAIL_DeltaModulationChannel3
	INC <ErrorCode

	;;; Test G [APU Delta Modulation Channel]: A looping sample will re-load the sample length from $4013 every time the sample loops. ;;;
	LDA #$CF	; loop + enable IRQ flag! (and the fastest sample rate)
	STA $4010
	LDA #$10
	STA $4015
	JSR ClockslideFromWord
	.word 26352
	LDA #02
	STA $4013	; sample length is now 33.
	JSR Clockslide_4320
	LDA #$8F	; disable the loop
	STA $4010
	JSR Clockslide_10000
	LDA $4015
	BMI FAIL_DeltaModulationChannel3 ; The IRQ flag should not have been set.
	AND #$10
	BEQ FAIL_DeltaModulationChannel3 ; it should still be playing.
	JSR Clockslide_4320
	LDA $4015	; the DMC should have stopped by now.
	BPL FAIL_DeltaModulationChannel3 ; The IRQ flag should have been set.
	AND #$10
	BNE FAIL_DeltaModulationChannel3
	INC <ErrorCode
	BNE FAIL_DeltaModulationChannelC2 ; branch around another fail condition.

FAIL_DeltaModulationChannel3:
	JMP FAIL_AndDisableAudioChannels
;;;;;;;;;;;;;;;;;
	
FAIL_DeltaModulationChannelC2:
	;;; Test H [APU Delta Modulation Channel]: Writing $00 to $4013 should result in the following sample being 1 byte long. ;;;
	LDA #$0F	; disable IRQ and loop.
	STA $4010
	LDA #0
	STA $4013 ; 1-byte sample.
	LDA #$10
	STA $4015
	JSR ClockslideFromWord
	.word 1728
	LDA $4015	; the DMC should have stopped by now.
	AND #$10
	BNE FAIL_DeltaModulationChannel3
	INC <ErrorCode

	;;; Test I [APU Delta Modulation Channel]: There should be a one-byte buffer that's filled immediately if empty. ;;;
	LDA #$8F
	STA $4010 ; enable IRQ flag, fastest speed.
	LDA #1
	STA $4013 ; 17 byte sample.
	LDA #$10
	STA $4015 ; enable the DMC
	LDA #$10
TEST_DeltaModulationChannelTestILoop:
	AND $4015 ; Loop until the sample ends.
	BNE TEST_DeltaModulationChannelTestILoop
	JSR ClockslideFromWord
	.word 1758
	LDA #0
	STA $4013 ; 1 byte sample.
	LDA #$10
	STA $4015 ; Enable DMC
	LDA $4015 ; Immediately read from $4015: (There's a 50% chance the DMA occurs when the address bus is pointing to $4015. That doesn't change anything though.)
	AND #$90  ; The IRQ flag should be set, and the sample should have ended.
	CMP #$80
	BNE FAIL_DeltaModulationChannel3
	LDA #$10
	STA $4015 ; we go again.
	LDA $4015	
	BEQ FAIL_DeltaModulationChannel3
	; at this point we are playing audio.
	JSR ClockslideFromWord
	.word 1728
	; and now we aren't
	LDA $4015	
	AND #$10
	BNE FAIL_DeltaModulationChannel3
	INC <ErrorCode
	; Thanks again to blargg for those tests!
	; Now to extend this suite for some specific timing tests.
	
	;;; Test J [APU Delta Modulation Channel]: Check that the DMASync_50CyclesRemaining function works in this emulator ;;;	
	JSR DMASync_50CyclesRemaining
	JSR Clockslide_47
	LDA $4000	; [Read Opcode] [Read Operand] [Read Operand] [DMC DMA! Data bus = $00] [Read Open Bus]
	BNE FAIL_DeltaModulationChannel3	; and if the read from $4000 wasn't $00, then fail the test.
	INC <ErrorCode

	;;; Test K [APU Delta Modulation Channel]: Check that that Sample Address overflows to $8000 instead of $0000 ;;;
	; This requires the DMC DMA to update the data bus, so you need to have open bus emulation correct.	
	;
	; Just so you know, the value at address $8000 is $EA. (A NOP instruction)
	JSR DMASync_50CyclesRemaining
	LDA #4		;+2
	STA $4013	;+4 sample length = #4 * 16 + 1 = 65 (or $41 in hex)
	LDA #$FF	;+2
	STA $4012	;+4 Sample address is $FFC0
	LDA #$4F	;+2
	STA $4010	;+4 fastest rate. (also loop, so it refreshes the address and length)
	LDX #$0	;+2
	; 30 CPU cycles left.
	JSR Clockslide_30
	; DMA that reloads all the stuff.
	; Next DMA in 428 cycles
	JSR ClockslideFromWord
	.word 425
	; Next DMA in 3 cycles
TEST_DMC_OverflowLoop: ; DMA every 432 CPU cycles.
	LDA $4000 ;+3 [DMA start] +5	Read from the DMC DMA's modification to the data bus.
	JSR ClockslideFromWord
	.word 417
	INX	; +2   Increment X for the next loop.
	CPX #$41 ; +2   If X = $41, we exit the loop.
	BNE TEST_DMC_OverflowLoop ; +3 if looping. +2 if not. (total outside the clockslide = 29. 432-29 = 403)
	; now that A = the $40th byte read:
	CMP #$EA
	BNE FAIL_DeltaModulationChannel4
	INC <ErrorCode

	;;; Test L [APU Delta Modulation Channel]: Check that the DMA will be delayed by 1 CPU cycle if the write to $4015 (which enables the DMC) occurs 2 cycles before the DMA timer reaches 0. ;;;
	; Keep in mind, at the moment we're writing $10 to $4015, the DMC sample still has 1 bit remaining before the buffer is cleared.
	; Which poses an interesting question. Do we run a load DMA (because we wrote to $4015), or a reload DMA (because the last bit in the buffer has been read)? 
	; So the order of operations is: 
	; - Write $10 to the $4015. The Delta Modulation Channel will be enabled in 3 CPU cycles.
	; - Timer reaches zero, and the last bit in the buffer has been read, attempt to run a DMC DMA on the next CPU cycle.
	; - We're ready for the DMA, but the Delta Modulation Channel isn't enabled yet! Wait another cycle.
	; - The DMC is enabled this time, so the DMA occurs.
	;
	; Per my current understanding, if a sample is playing, you disable the DMC, and the final bit is read from the buffer, the DMA will still attempt to run every cycle until the DMC is re-enabled.
	; It just doesn't run until the DMA is enabled, 2 or 3 cycles after a write to $4015.
	JSR DMASync_50CyclesRemaining
	LDA #0		;+2
	STA $4015	;+4 disable DMC.
	LDA #0		;+2
	STA $4013	;+4
	LDA #$4F	;+2
	STA $4010	;+4 loop sample. (and use the fastest sample rate)
	; 32 cycles remaining until the DMC timer hits 0
	JSR Clockslide_25
	; The timer is now 7
	LDA #$10	;+2	(5 cycles left)
	STA $4015	; Enable the DMC with 2 cycles until the DMA timer hits 0)
	; it will be delayed by 1 cycle, causing an alignment cycle. This DMA will be 3 CPU cycles long instead of the typical 4.
	LDA <$00 ; +3 cycles.	[read opcode] [read operand] [attempt DMC DMA, the DMC Channel isn't enabled yet, so read from address $0000]
	; +3 cycles from the DMA. [Get Halt] [Put] [Get] ; 
	; now we wait for the DMA again.
	; it will occur in 432-5 (=427) cycles.
	JSR ClockslideFromWord
	.word 424	; 3 cycles left.
	LDA $4000 ; [read opcode] [read operand] [read operand] [DMC DMA] [Read open bus]
	BNE FAIL_DeltaModulationChannel4
	INC <ErrorCode
	
	;;; Test M [APU Delta Modulation Channel]: Check that the DMA will be delayed by 2 CPU cycles if the write to $4015 occurs 1 cycles before the DMA timer reaches 0. ;;;
	; The order of operations is: 
	; - Write $10 to the $4015. The Delta Modulation Channel will be enabled in 3 CPU cycles.
	; - Timer reaches zero, and the last bit in the buffer has been read, attempt to run a DMC DMA on the next CPU cycle.
	; - We're ready for the DMA, but the Delta Modulation Channel isn't enabled yet! Wait another cycle.
	; - We're ready for the DMA, but the Delta Modulation Channel isn't enabled yet! Wait another cycle.
	; - The DMC is enabled this time, so the DMA occurs.
	JSR DMASync_50CyclesRemaining
	LDA #0		;+2
	STA $4015	;+4 disable DMC.
	LDA #0		;+2
	STA $4013	;+4
	LDA #$4F	;+2
	STA $4010	;+4 loop sample. (and use the fastest sample rate)
	; 32 cycles remaining until the DMC timer hits 0
	JSR Clockslide_26
	; The timer is now 6
	LDA #$10	;+2	(4 cycles left)
	STA $4015	; Enable the DMC with 1 cycles until the DMA timer hits 0)
	; it will be delayed by 1 cycle, causing an alignment cycle. This DMA will be 3 CPU cycles long instead of the typical 4.
	LDA <$00 ; +3 cycles.	[read opcode] [attempt DMC DMA, the DMC Channel isn't enabled yet, so read operand] [attempt DMC DMA, the DMC Channel isn't enabled yet, so read from address $0000]
	; +4 cycles from the DMA. [Put] [Get Halt] [Put] [Get] ; 
	; now we wait for the DMA again.
	; it will occur in 432-5 (=427) cycles.
	JSR ClockslideFromWord
	.word 423	; 3 cycles left.
	LDA $4000 ; [read opcode] [read operand] [read operand] [DMC DMA] [Read open bus]
	BNE FAIL_DeltaModulationChannel4
	INC <ErrorCode
	BNE FAIL_DeltaModulationChannelC3
FAIL_DeltaModulationChannel4:
	JMP FAIL_AndDisableAudioChannels
FAIL_DeltaModulationChannelC3:

	;;; Test N [APU Delta Modulation Channel]: Check that the DMA will be delayed by 3 CPU cycles if the write to $4015 occurs the same CPU cycle the DMA timer reaches 0. ;;;
	; The order of operations is: 
	; - Write $10 to the $4015. The Delta Modulation Channel will be enabled in 3 CPU cycles.
	; 	- On the same cycle, the timer reaches zero, and the last bit in the buffer has been read, attempt to run a DMC DMA on the next CPU cycle.
	; - We're ready for the DMA, but the Delta Modulation Channel isn't enabled yet! Wait another cycle.
	; - We're ready for the DMA, but the Delta Modulation Channel isn't enabled yet! Wait another cycle.
	; - We're ready for the DMA, but the Delta Modulation Channel isn't enabled yet! Wait another cycle.
	; - The DMC is enabled this time, so the DMA occurs.
	JSR DMASync_50CyclesRemaining
	LDA #0		;+2
	STA $4015	;+4 disable DMC.
	LDA #0		;+2
	STA $4013	;+4
	LDA #$4F	;+2
	STA $4010	;+4 loop sample. (and use the fastest sample rate)
	; 32 cycles remaining until the DMC timer hits 0
	JSR Clockslide_27
	; The timer is now 5
	LDA #$10	;+2	(3 cycles left)
	STA $4015	; Enable the DMC with 0 cycles until the DMA timer hits 0)
	; it will be delayed by 1 cycle, causing an alignment cycle. This DMA will be 3 CPU cycles long instead of the typical 4.
	LDA <$00 ; +3 cycles.	[attempt DMC DMA, the DMC Channel isn't enabled yet, so read opcode] [attempt DMC DMA, the DMC Channel isn't enabled yet, so read operand] [attempt DMC DMA, the DMC Channel isn't enabled yet, so read from address $0000]
	; +3 cycles from the DMA. [Get Halt] [Put] [Get]
	; now we wait for the DMA again.
	; it will occur in 432-5 (=427) cycles.
	JSR ClockslideFromWord
	.word 422	; 3 cycles left.
	LDA $4000 ; [read opcode] [read operand] [read operand] [DMC DMA] [Read open bus]
	BNE FAIL_DeltaModulationChannel4
	
	;; END OF TEST ;;
	LDA #$00
    STA $4015	; disable all audio channels.
	LDA #1
	RTS
;;;;;;;

FAIL_DMC_Conflicts1:
	JMP FAIL_AndDisableAudioChannels
;;;;;;;;;;;;;;;;;

TEST_VblankSync_PreTest:
	; This runs almost immediately after power on, in order to check if the VBlank Sync routine won't loop infinitely.
	LDA $2002
	BPL TEST_VblankSync_PreTest
	; We are now in VBlank, but there's a large window in which this could have occurred.
	; LDA [Read Opcode] [Read Operand] [Read Operand] * [Read $2002]
	; BPL [Read Opcode] [Read Operand] [Dummy Read, move PC]
	; A 7 CPU cycle window is a bit large.
	; At the moment we execute this code, all we know is that the VBlank flag was set between 3 and 10 CPU cycles ago.
	; So the VBlank flag will be set between 29770.66 and 29777.66 CPU cycles.
	; With rendering disabled, every 29781 CPU cycles will "fall back" 1 PPU cycle.
	; The plan: Read $2002 in exactly 29770 CPU cycles. (0.66 CPU cycles too early.)
	; Then, stall for 29781 CPU cycles, and read $2002 again.
	; This will take a minimum of 3 frames to exit, and a maximum of 24 frames.
	; If it takes longer than 24 frames, it can be assumed the frame timing has the wrong number of CPU/PPU cycles, and could never use my VBlank sync routines.
	LDX #0 ; +2 cycles.
	JSR ClockslideFromWord
	.word 29765
TEST_VblSyncPreTest_Loop:
	LDA $2002	;+3 [VBlank happens here?] +1
	BMI TEST_VblSyncPreTest_GoodEnding; +2
	INX; +2
	CPX #25 ; +2
	BEQ TEST_VblSyncPreTest_BadEnding ; +2
	JSR ClockslideFromWord
	.word 29766
	JMP TEST_VblSyncPreTest_Loop;+3
	
TEST_VblSyncPreTest_GoodEnding:
	LDA #1
	STA <result_VblankSync_PreTest
	RTS
TEST_VblSyncPreTest_BadEnding:
	LDA #$80	; I use $80 so my VBL sync routine can start by running `LDA <result_VblankSync_PreTest` `BMI FAIL`
	STA <result_VblankSync_PreTest
	RTS
;;;;;;;

TEST_DMABusConflict:
	
	; NOTE:
	; The bus conflict with the DMC DMA has two halves.
	; - The value the CPU reads.
	; - The value that the DMC DMA reloads the shift counter with.
	; These values are different, and this test can only check for the value the CPU sees.
	; In fact, the only way I would be able to check for the value going into the APU shift register would be with the CPU Revision G pin 30 "CPU Test Mode" stuff.
	; - Since this requires modified hardware, I'm not making a test for that in this ROM. Perhaps a future ROM though...

	; A very similar test to [APU Register Activation]. In fact, I highly suggest you pass that test before looking into this one, as it's slightly more complicated.
	; As a recap, when the 6502 address bus is in the range $4000 to $401F, the APU registers are active (including mirrors of them.)
	; Except the registers aren't just active from $4000 to $40FF. They are active everywhere. Every $20 bytes across the entire address space will be mirrors of the APU registers.
	; Luckily, only 3 of the APU registers have readable values, and the rest are just open bus.
	; So when the 6502 address bus is in the range $4000 to $401F, a DMC DMA reading a sample at address, for example, $FF16 will encounter a bus conflict with controller port 1!
	; The bus conflict is works like this:
	;	- Bits 5, 6, and 7 of the controller port are typically open bus, but in this instance, those 3 bits will be bits 5, 6, and 7 of the sample value read by the DMA, while the rest of the bits are a standard controller read.
	; 	- You could easily emulate this as two lines:
	; 		- Read(CurrentSampleAddress); 
	; 		- Read(0x4000 | (CurrentSampleAddress & 0x1F)); 
	;	- But of course, in reality there is only a single read per CPU cycle.
	;	- (friendly reminder that reading from $4015 does not update the data bus)
	;
	; Anyway, if you passed [APU Register Activation], you should have a good idea at what's going on.
	; We're going to be running a series of DMA's, and syncing them all with a read from $4000, such that the data bus is changed by the DMA 1 cycle before the Open bus read.
	; Then, if the bus conflict happens, we can see that will well timed DMAs and open bus reads.
	;
	; Please don't press anything on controller 2 during this test. :)

	JSR ReadController1 ; This strobes controllers and read controller 1 8 times. Controller 2 is left unread, so again, holding buttons on controller 2 will fail this test.
	
	;;; Test 1 [DMA Bus Conflicts]: Check that the DMASync_50CyclesRemaining function works in this emulator ;;;	
	JSR DMASync_50CyclesRemaining
	JSR Clockslide_47
	LDA $4000	; [Read Opcode] [Read Operand] [Read Operand] [DMC DMA! Data bus = $00] [Read Open Bus]
	BNE FAIL_DMC_Conflicts1	; and if the read from $4000 wasn't $00, then fail the test.
	INC <ErrorCode

	;;; Test 2 [DMA Bus Conflicts]: The bus conflicts exist. ;;;
	; I know, we're jumping right into this one.
	; Anyway, here's how the test works.
	; I'm going to read about $40 samples with DMAs, and compare the values read with a look-up-table answer sheet. It's one of those.
	; And hey, for the fun of it, let's also set the frame counter IRQ flag, which gets cleared by reading $4015.
	LDA #$00
	STA $4017
	JSR Clockslide_30000
	; Okay cool, the frame counter IRQ flag should now be set.
	
	JSR DMASync_50CyclesRemaining
	LDA #4		;+2
	STA $4013	;+4 sample length = #4 * 16 + 1 = 65 (or $41 in hex)
	LDA #$BF	;+2
	STA $4012	;+4 Sample address is $FFC0
	LDA #$4F	;+2
	STA $4010	;+4 fastest rate. (also loop, so it refreshes the address and length)
	LDX #$0	;+2
	; 30 CPU cycles left.
	JSR Clockslide_30
	; DMA that reloads all the stuff.
	; Next DMA in 428 cycles
	LDA #$00
	STA $4017	; Keep the interrupt flag set, but refresh the timer.
	JSR ClockslideFromWord
	.word 419
	; Next DMA in 3 cycles
TEST_DMC_ConflictLoop: ; DMA every 432 CPU cycles.
	LDA $4000 ;+3 [DMA start] +5	Read from the DMC DMA's modification to the data bus.
	STA $500, X
	JSR Clockslide_400
	LDA #$00
	STA $4017	; Keep the interrupt flag set, but refresh the timer.
	NOP
	NOP
	NOP
	INX	; +2   Increment X for the next loop.
	CPX #$40 ; +2   If X = $40, we exit the loop.
	BNE TEST_DMC_ConflictLoop ; +3 if looping. +2 if not. (total outside the clockslide = 29. 432-29 = 403)
	; Cool, now all $40 of those reads are stored at address $500.
	; Let's build ourselves the answer key.
	; ideally, it looks like this:
	;.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $01, $00, $00, $00, $00, $00, $00, $00, $00, $00
	;.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $E1, $E0, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	; with offset $16 and $17 containing the controller bus conflicts. --------------------------------------------------^^^--^^^
	; Let's read from the controller port to see which bits are open bus. This changes depending on the console model.
	JSR DisableRendering
	LDA #$FF
	JSR SetPPUReadBufferToA
	STA $2002
	LDX #$20
	LDA $3FF6, X
	STA <$50
	LDA $3FF7, X
	STA <$51
	; This contains the controller bits, but also every floating bit was set to a 1.
	; let's reproduce this, but with the floating bits as 0's.
	LDA #$00
	JSR SetPPUReadBufferToA
	STA $2002
	LDX #$20
	LDA $3FF6, X
	EOR <$50
	STA <$52
	LDA $3FF7, X
	EOR <$51
	STA <$53
	; Now we know exactly which bits were open bus for each controller.
	; let's separate the initial results from this new mask:
	LDA <$52
	EOR #$FF
	AND <$50
	STA <$52
	LDA <$53
	EOR #$FF
	AND <$51
	STA <$53
	; Okay, now we have *just* the controller bits. These here are the results for offset $16 and $17 of the test.

	; So, to recap:
	; $50 and $51: Reads from the controller with the floating bits set to 1.
	; $52 and $53: Reads from the controller with the floating bits set to 0.	
	; We'll get to these in a moment:
	
	LDX #0
DMC_Conflicts_AnswerLoop:
	TXA
	AND #$1F
	CMP #$16
	BEQ DMC_Conflicts_AnswerMid
	CMP #$17
	BEQ DMC_Conflicts_AnswerMid
	TXA
	CMP #$20
	BCC DMC_Conflicts_AnswerZero
	LDA $500, X
	CMP #$FF
	BNE FAIL_DMC_Conflicts
	JMP DMC_Conflicts_AnswerMid
DMC_Conflicts_AnswerZero:
	LDA $500, X
	BNE FAIL_DMC_Conflicts
DMC_Conflicts_AnswerMid:
	INX
	CPX #$40
	BNE DMC_Conflicts_AnswerLoop
	
	; Okay, we have confirmed everything except the controllers were correct.
	; Now let's check the controllers.
	
	LDA $516
	CMP <$52 ; controller 1, but all the floating bits are zero.
	BNE FAIL_DMC_Conflicts
	LDA $517
	CMP <$53 ; controller 2, but all the floating bits are zero.
	BNE FAIL_DMC_Conflicts
	LDA $536
	CMP <$50 ; controller 1, but all the floating bits are one.
	BNE FAIL_DMC_Conflicts
	LDA $537
	CMP <$51 ; controller 2, but all the floating bits are one.
	BNE FAIL_DMC_Conflicts

	
TEST_DMC_Test3:
	INC <ErrorCode

	;;; Test 3 [DMA Bus Conflicts]: The bus conflicts clears the APU Frame Counter Interrupt Flag. ;;;
	LDA $4015	; The bus conflict will read from $4015, clearing the frame counter's interrupt flag. 
	AND #$40
	BNE FAIL_DMC_Conflicts	; so if this is non-zero, the flag was still set, failing the test.
	
	LDA #$00
    STA $4015	; disable all audio channels.
	
	INC <ErrorCode
	;;; Test 4 [DMA Bus Conflicts]: Final check that the controller has floating bits at all, otherwise this can return incorrectly. ;;;
	LDA <$50
	AND #$0F ; mask away upper nybble.
	BEQ FAIL_DMC_Conflicts
	
	;; END OF TEST ;;
	; This should return a 1 (front loader), a 5 (top loader), or a 9 (famicom).
	
	RTS
;;;;;;;
	
FAIL_DMC_Conflicts:
	JMP FAIL_AndDisableAudioChannels
;;;;;;;;;;;;;;;;;

TEST_ImpliedDummyRead_BRKed:; This is where the PC *should* go after reading an opcode from $4015 during this test.
	PLA
	AND #$10 ; Check if we ran a BRK or if this was an IRQ.
	BEQ TEST_ImpliedDummyReadIRQed ; (This is needed when verifying the dummy read of the RTI instruction.)
	PHA
	LDX <Copy_SP
	TXS
	INC <$60 ; Mark address $60 as 1, indicating that we ran a BRK.
	JMP TEST_ImpliedDummyRead_Post ; And jump back to where you should go.

TEST_ImpliedDummyReadIRQed:
	PLA
	PLA
	JMP TEST_ImpliedDummyRead_Post ; And jump back to where you should go.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	
Test_ImpliedDummyRead_WaitForFrameCounterFlag:
	LDX <Copy_X			; +2 cycles (This makes it easier to follow in a tracelog.)
	LDA #$4F			; +2 cycles.
	STA $4010			; +4 cycles. Make this sample loop.
	LDA #$00			; +2 cycles.
	STA $4017			; +4 cycles. reset the frame counter.
	JSR Clockslide_29780; +29780. NOTE: Do not optimize with ClockslideFromWord! Write cycles throw off the DMA.
	JSR Clockslide_100	; +100. wait long enough for the frame counter to be set.
	; so far, we've ran 29898 cycles since leaving our "DMA Sync in 50 CPU cycles." subroutine.
	; Luckily, I set the DMA to loop every 432 CPU cycles.
	; 113 cycles until the DMA
	LDA #$0F			; +2 cycles.
	STA $4010			; +4 cycles. Make this stop looping.
	NOP	; stall for 2 cycles.
	SEI ; set interrupt flag.
	; 107 cycles until DMA
	JSR Clockslide_38
	RTS
;;;;;;;

ImpliedDummyRead_NoBit5:
	JSR DMASyncWith48	; 50 cycles until DMA.
	JSR Test_ImpliedDummyRead_WaitForFrameCounterFlag
	JSR Clockslide_36	;19 cycles until DMA.
	LDA #HIGH(TEST_ImpliedDummyRead_Post)
	PHA
	LDA #LOW(TEST_ImpliedDummyRead_Post)
	PHA
	TSX	; For the TXS test.
	DEX	; Also DEX since we're gonna PHA before the TXS runs.
	LDA #$A4 ; 3 cycles until DMA
	JMP $400F; [Read opcode] [Read operand] [Read operand] 
	; [DMC DMA, data bus = $48]
	; PHA [data bus = A (A = $A4)] [also dummy read.]
	; LDY <$A4 [Read opcode] [Read operand] [read address $A4, a value of $A5]
	; LDA <$A5 [Read opcode] [Read operand] [Read address $A5, the opcode we want to test.]
	; NOP [Read Opcode] [Dummy Read $4015 (This should clear the Frame Counter interrupt.)]
	; [Read opcode from $4015. Hopefully, a BRK.]

ImpliedDummyRead_Bit5:
	JSR DMASyncWithA5	; 50 cycles until DMA.
	JSR Test_ImpliedDummyRead_WaitForFrameCounterFlag ; wait for the APU frame counter IRQ flag to be set. 55 cycles until DMA.
	JSR Clockslide_47; waste 47 cycles from clockslides. 8 cycles until DMA
	LDA #$A5 ; 6 cycles until DMA
	JSR $4012; [Read opcode] [Read operand] [Dummy Read] [Push PCH] [Push PCL] [Read operand] 
	; [DMC DMA, data bus = $A5]
	; LDA <$A5 [Read opcode] [Read operand] [read address $A5, Data bus = the opcode of the instruction we want to test.]
	; NOP [Read Opcode] [Dummy Read $4015 (This should clear the Frame Counter interrupt.)]
	; [Read opcode from $4015. Hopefully, a JSR.]
	; And here's how the JSR instruction will work:
	; [Read $4015: 20] [Read $4016: 21] [dummy read stack] [Push PCH: 40] [Push PHL: 16] [read $4017: 00]
	; Keep in mind, the open bus value when reading controller 2 will be 16, which gets masked away, as only the upper 3 bits of controller 2 matter.
	;	- Or if this is a top-loader console, bit 2 is also open bus, so the read from $4017 will return $04. Address $0421 is also $00.
	;
	JMP TEST_ImpliedDummyRead_Post


ImpliedDummyRead_PLP_PLA: ; PLP, PLA
	JSR DMASyncWith48	; 50 cycles until DMA.
	JSR Test_ImpliedDummyRead_WaitForFrameCounterFlag
	JSR Clockslide_39; 99 cycles from clockslides. 19 cycles until DMA
	LDA #HIGH(TEST_ImpliedDummyRead_Post-1) ; 17 cycles until DMA
	PHA		 ; 15 cycles until DMA
	LDA #LOW(TEST_ImpliedDummyRead_Post-1) ; 11 cycles until DMA
	PHA		 ; 12 cycles until DMA
	LDA <$A5 ; 6 cycles until DMA
	JMP $4013; [Read opcode] [Read operand] [Dummy Read] [Push PCH] [Push PCL] [Read operand] 
	; [DMC DMA, data bus = $48]
	; PHA [data bus = A (A = the opcode we want to test)] [also dummy read.]
	; PLA [Read Opcode] [Dummy Read $4015 (This should clear the Frame Counter interrupt.)] [Dummy Read from stack (no way to test for this)] [Pull A from stack]
	; [Read opcode from $4015. Hopefully, a BRK.]

ImpliedDummyRead_PHP: ; PHP
	; PHP should push $3C to the stack, so an RTS instruction (failing the test) would "return" to address $063C:
	LDA #$4C
	STA $063C
	LDA #HIGH(TEST_ImpliedDummyRead_Post)
	STA $063D
	LDA #LOW(TEST_ImpliedDummyRead_Post)
	STA $063E

	JSR DMASyncWith68	; 50 cycles until DMA.
	JSR Test_ImpliedDummyRead_WaitForFrameCounterFlag
	JSR Clockslide_40; 99 cycles from clockslides. 19 cycles until DMA
	LDA #06 ; 17 cycles until DMA (RTS fail-safe return to page 6)
	PHA		 ; 15 cycles until DMA
	LDX #$A5
	LDA #$A6 ; 6 cycles until DMA
	PHA
	; Despite PHA's opcode not having bit 5 set, writing A5 will set that bit.
	JMP $400F; [Read opcode] [Read operand] [Dummy Read] [Push PCH] [Push PCL] [Read operand] 
	; [DMC DMA, data bus = $68]
	; PLA [Pull off A6] [also dummy read.] (4 cycles)
	; LDX <$A6 [Read opcode] [Read operand] [read address $A6, Data bus = $A5.] (3)
	; LDA <$A5 [Read opcode] [Read operand] [read address $A5, Data bus = the opcode of the instruction we want to test.] (3)
	; PHP [Read Opcode] [Dummy Read $4015 (This should clear the Frame Counter interrupt.)] [Push Processor ($3C) to stack]
	; [Read opcode from $4015. Hopefully, a JSR.]
	
ImpliedDummyRead_PHA: ; PHA
	JSR DMASyncWith68	; 50 cycles until DMA.
	JSR Test_ImpliedDummyRead_WaitForFrameCounterFlag
	JSR Clockslide_35; 99 cycles from clockslides. 19 cycles until DMA
	LDA #HIGH(TEST_ImpliedDummyRead_Post)
	PHA
	LDA #LOW(TEST_ImpliedDummyRead_Post)
	PHA
	LDX #$A5
	LDA #$A6 ; 6 cycles until DMA
	PHA
	; Despite PHA's opcode not having bit 5 set, writing A5 will set that bit.
	JMP $400F; [Read opcode] [Read operand] [Dummy Read] [Push PCH] [Push PCL] [Read operand] 
	; [DMC DMA, data bus = $48]
	; PLA [Pull off A6] [also dummy read.] (4 cycles)
	; LDX <$A6 [Read opcode] [Read operand] [read address $A6, Data bus = $A5.] (3)
	; LDA <$A5 [Read opcode] [Read operand] [read address $A5, Data bus = the opcode of the instruction we want to test.] (3)
	; PHA [Read Opcode] [Dummy Read $4015 (This should clear the Frame Counter interrupt.)] [Push A ($48) to stack]
	; [Read opcode from $4015. Hopefully, a BRK.]
	
TEST_ImpliedDummyRead_Check:
	STA <$A5 ; Store the opcode you want to test.
	TSX
	STX <Copy_SP
	
	LDA #0
	STA <$60 ; address $60 will be a 1 if we executed a BRK, and a 0 if we executed an RTI
	JSR ReadController1 ; We need controller 1 to be fully clocked, and controller 2 unclocked.
	
	; To make a long story short, we're going to be executing code from open bus.
	; This code will ideally lead to a BRK, but hey- check this out! Some of the instructions we're testing can change the stack pointer!
	; And also we need to make sure the dummy read on $4015 lands on a specific alignment of the APU cycle.
	; Anyway, some instructions can easily re-use the same routine as other instructions, but once we start checking PHP, PHA, PLP, PLA, RTI, BRK, and RTS, we need unique functions for most of these.
	; This subroutine determines which function to run based on the value of hte opcode we're testing for.
	
	LDA #$A5 ;
	STA <$A6 ; Make sure address $A6 has the value $A5. Open bus tomfoolery, such that opcode $A6 (LDY ZeroPage) will read $A5 from address $A6, leading to an LDA ZeroPage instruction on address $A5, reading the opcode we want to test.
	STA <$A4 ; Make sure address $A4 has the value $A5. Open bus tomfoolery, such that opcode $A4 (LDX ZeroPage) will read $A5 from address $A4, leading to an LDA ZeroPage instruction on address $A5, reading the opcode we want to test.
	
	LDA <$A5 ; Check the opcode
	AND #$20 ; Is bit 5 set? That changes the value read from $4015, so we need to test these separately.
	BNE TEST_ImpliedDummyRead_Check_Bit5

	LDA <$A5 ; Okay, so bit 5 is not set. Is this a BRK instruction?
	CMP #$08 ; PHP?
	BEQ TEST_ImpliedDummyRead_Check_PHP
	CMP #$48 ; PHA?
	BEQ TEST_ImpliedDummyRead_Check_PHA
	
	JMP ImpliedDummyRead_NoBit5 ; Okay cool, it's actually just a regular implied-addressed instruction without bit 5 set. Run the standard routine.

TEST_ImpliedDummyRead_Check_PHP:
	JMP ImpliedDummyRead_PHP ; Run the version of the test that is specialized for the PHP instructions.
TEST_ImpliedDummyRead_Check_PHA:
	JMP ImpliedDummyRead_PHA ; Run the version of the test that is specialized for the PHA instructions.

TEST_ImpliedDummyRead_Check_Bit5:

	LDA <$A5 ; Okay, so bit 5 is set. Is this a PLP instruction?
	CMP #$28 ; PLP?
	BEQ TEST_ImpliedDummyRead_Check_PLP_PLA
	CMP #$68 ; PLA?
	BEQ TEST_ImpliedDummyRead_Check_PLP_PLA

	JMP ImpliedDummyRead_Bit5 ; Okay cool, it's actually just a regular implied-addressed instruction with bit 5 set. Run the standard bit-5-set routine.

TEST_ImpliedDummyRead_Check_PLP_PLA:
	JMP ImpliedDummyRead_PLP_PLA ; Run the version of the test that is specialized for the BRK and RTI instructions.


	NOP ; Some loops might jump a byte early in the event of failure.
TEST_ImpliedDummyRead_Post:

	LDA <$A5 ; Now we evaluate the results of the test. Real quick, BRK, RTI, JSR, and RTS don't actually move the PC away before the double-read from $4015, so let's read from $4015 to check if the dummy read occurred.
	BEQ TEST_ImpliedDummyRead_Eval_BRK_RTI_RTS
	CMP #$40 ; RTI?
	BEQ TEST_ImpliedDummyRead_Eval_BRK_RTI_RTS
	CMP #$60 ; RTS?
	BEQ TEST_ImpliedDummyRead_Eval_BRK_RTI_RTS
	; Okay cool. If not one of those, the BRK routine (only runs if the dummy read occurred) will write $01 to address $60.
	LDA <$60
	RTS

TEST_ImpliedDummyRead_Eval_BRK_RTI_RTS:
	LDA $4015  ; Check bit 6
	AND #$40
	EOR #$40 ; And flip this bit, so if it *was* a 1, then you fail.
	RTS
;;;;;;;

	
TEST_ImpliedDummyRead_BackupRAM:
	; Let's copy this value to somewhere that won't get overwritten.
	LDX #0
TEST_IDR_BackupRAM_loop:
	LDA <$00, X
	STA $700, X
	LDA #0
	STA <$00, X
	INX
	BNE TEST_IDR_BackupRAM_loop
	RTS
;;;;;;;
	
FAIL_ImpliedDummyRead:
	JSR TEST_ImpliedDummyRead_RestoreRAM
	JMP TEST_Fail
	
TEST_ImpliedDummyRead:
	JSR TEST_ImpliedDummyRead_BackupRAM
	; Well, before the madness begins, let's make sure some pre-requisites are met.
	;;; Test 0 [Implied Dummy Reads]: SLO Absolute, X is properly emulated. ;;;
	; This is used to verify the timing that the Frame Counter Interrupt flag gets cleared.
	JSR TEST_SLO_1F
	LDX #0
	STX <ErrorCode
	CMP #1
	BNE FAIL_ImpliedDummyRead1
	INC <ErrorCode

	;;; Test 1 [Implied Dummy Reads]: Controller ports only have bit 0 and open bus. And maybe famicom microphone. ;;;
	; Confirm there's nothing odd going on with the controller ports.
	LDA $4016
	AND #$BA
	BNE FAIL_ImpliedDummyRead1
	LDA $4017
	AND #$BE
	BNE FAIL_ImpliedDummyRead1
	INC <ErrorCode

	;;; Test 2 [Implied Dummy Reads]: Prerequisite check. Does the frame counter interrupt flag get set if we enable it? ;;;
	LDA #0
	STA $4017
	JSR ClockslideFromWord
	.word 29880
	LDA #0
	LDA $4015
	CMP #$40
	BNE FAIL_ImpliedDummyRead1
	; As a means of preventing these error codes from stretching beyond the alphabet, I'm going to also check for the get/put cycle behavior of clearing this flag under error code 2.
	; See [APU Frame Counter IRQ] test 6 and 7.
	LDA #$00	
	STA $4017	; 4-step mode, enable IRQ
	JSR Clockslide_30000 ; wait long enough that the IRQ flag would be set.
	JSR OAMDMAWithPage2 ; align with "get" cycle.
	LDA #0    ; (get), (put)
	LDX #0    ; (get), (put)
	.byte $1F	; (get) : SLO Absolute, X
	.word $4015 ; (put), (get), (put) : This reads from $4015 twice!
	BNE FAIL_ImpliedDummyRead1 ; If SLO is properly emulated, you might see bit 7 set here (failing the test). The flag is actually cleared before the second read, so it bit 7 should be 0.
	; This test *very deliberately* makes sure the double-reads from $4015 will always have bit 6 cleared before the second read, so we don't need to test for the alternate alignment here.

	INC <ErrorCode
	BNE TEST_ImpliedDummyReadPreReqContinue

FAIL_ImpliedDummyRead1:
	JMP FAIL_ImpliedDummyRead
;;;;;;;;;;;;;;;;;
TEST_ImpliedDummyReadPreReqContinue:
	;;; Test 3 [Implied Dummy Reads]: Prerequisite check. Does a modified version of DMA + Open Bus pass? ;;;
	LDA $700+result_DMCDMASync_PreTest	; If this emulator fails the pre-test for the DMA sync routine, then don't even bother trying.
	CMP #1
	BNE FAIL_ImpliedDummyRead1
	; I specifically need to know if the DMA + Open bus test would pass if I also stall long enough for the Frame Counter Interrupt Flag. It should still be in sync, and all that.
	JSR DMASyncWith48
	LDX <Copy_X			; +3 cycles (This makes it easier to follow in a tracelog.)
	LDA #$4F			; +2 cycles.
	STA $4010			; +4 cycles. Make this sample loop.
	LDA #$00			; +2 cycles.
	STA $4017			; +4 cycles. reset the frame counter.
	JSR Clockslide_29780; +29780 (Note to self, do not optimize with ClockslideFromWord. The read cycles throw off the DMAs)
	JSR Clockslide_100	; +100. wait long enough for the frame counter to be set.
	LDA #$0F			; +2 cycles.
	STA $4010			; +4 cycles. Make this stop looping.
	NOP	; stall for 2 cycles.
	SEI ; set interrupt flag.
	; 108 cycles until DMA
	JSR Clockslide_100;  8 cycles until DMA
	LDA #$A5 ; 6 cycles until DMA
	LDA $4000
	CMP #$48
	BNE FAIL_ImpliedDummyRead1
	INC <ErrorCode
	
	;;; Test 4 [Implied Dummy Reads]: Prerequisite check. Is open bus accurate enough for this test? ;;;
	; This test actually does work on an everdrive (and it would be nice not to fail because of unrelated open bus issues.)
	; ... we pretty much just need to verify that open bus from $4000 to $401F is good, and if address $4015 updates the data bus or not.
	LDA #$5A
	STA $2002	; ppu bus is now $5A
	LDX #$10
	LDA $3FF0, X	; Read ppu bus, read open bus. (this works on an everdrive too.)
	CMP #$5A
	BNE FAIL_ImpliedDummyRead1
	; We already confirmed SLO Absolute, X is accurate, so...
	LDA #0
	LDX #3
	.byte $1F
	.word $4015 ; SLO $4015, X
	; despite the first read being from $4015, the data bus won't be updated. The second read is from $4018, which will read #$40.
	; Then it gets SLO'd to be $80
	CMP #$80
	BNE FAIL_ImpliedDummyRead1
	LDA #$20
	STA $2002
	LDX #$25
	LDA $3FF0, X
	AND #$20
	BEQ FAIL_ImpliedDummyRead1
	
	
	; Check the open bus bits of the controller port.
	JSR WaitForVBlank
	LDA #$F0
	STA $2002	; Set the PPU IO bus to $F0
	LDX #$17
	LDA $3FFF, X ; dummy read $2006. (The data bus is now $F0) The offset moves the address bus to $4016, reading from controller 1 when the data bus was $F0.
	AND #$E0
	CMP #$E0 ; The open bus bits are all set.
	BNE FAIL_ImpliedDummyRead1
	LDA #$FF
	JSR SetPPUReadBufferToA
	LDX #$18
	LDA $3FFF, X ; dummy read $2007 (The data bus is now $F0) The offset moves the address bus to $4017, reading from controller 1 when the data bus was $F0.
	PHA
	JSR ResetScroll	; And reset the scroll, since we just moved "v" to $2400.
	PLA
	AND #$E0
	CMP #$E0 ; The open bus bits are all set.
	BNE FAIL_ImpliedDummyRead2
	
	; This next pre-requisite doesn't have an error code, because I assume the emulator will crash if it gets this wrong.
	; This is something you would have fixed if you pass the [Open Bus] test.

	; JSR works like this. (simplified)
	;	Read Opcode
	;	Read Operand
	;	Dummy read from the stack.
	;	Push PCH
	;	Push PCL
	;	Read Operand
	;
	; And yes, pushing to the stack updates the data bus.
	;
	; This is another test that would have been verified if I just ran the full [Open Bus] test, but you know... I really want the everdrive to be able to run this test.
	;
	; So we're going to JSR to open bus, and then RTS. And if we fail the test, it will probably crash or something. I don't know.
	; It's not really possible to know how an emulator would act if they got the order of operations wrong here. Something other than the 2nd operand would be on the data bus.
	JSR DMASyncWith60
	JSR Clockslide_43
	JSR $4000
	; and if we didn't crash, we passed the pre-requisite test. woo hoo.
	
	; And that should be all the pre-requisites.
	INC <ErrorCode

	;;; Test 5 through X [Implied Dummy Reads]: Do the implied instructions have dummy reads? (They should) ;;;
	; This test extends to every error code after this.
	
	; What are we testing for here?
	; The Implied Addressing mode instructions (NOP, ASL A, INX...) all have dummy reads on their second CPU cycle, reading from wherever the PC is.
	; So for instance, a NOP at address $8000 will dummy-read from address $8001. (since the PC is incremented before the second cycle)
	; pretty simple stuff, right?
	;
	; I suggest leaving it at that. You know what this test is checking for. Go forth and make those dummy reads. 
	; Trying to understand the following code is not necessary, and will drive you to madness.
	;
	; Do you even dare know how one tests for this?
	;
	; Abandon hope all ye who enter here.
	; This is without exaggeration, the most insane assembly code I have ever written.	
	
	; The idea:
	; Dummy read a read-sensitive register.
	;
	; Issue: The PPU registers have clock-alignment specific behavior changes, making the test too inconsistent. So we need to rely on the APU registers.
	;
	; The Idea take 2:
	; Dummy read $4015 to clear the Frame Counter Interrupt Flag, which will be clear when reading the next opcode.
	;
	; Issues:
	; Preparing an entire function to run inside open bus (setting up the opcode to be the instruction we want on the address we want to test) is not easy.
	; I need to sync a DMA while keeping the Frame Counter Interrupt Flag set. This DMA is used to change the data bus on the cycle after jumping to Open Bus.
	; The Frame Counter Interrupt Flag is only cleared when transitioning from a put cycle to a get cycle. (see [Frame Counter IRQ] test 6 and 7.)
	; When reading from $4015 as the opcode, bit 5 will be set if the opcode we tested had bit 5 set.
	; So making the Pass/Fail translate to a BRK/RTI will only work for half the instructions. The rest will be JSR/RTS.
	; I would *really* like it if this test did not crash in the event of failure, so I actually do need to make sure both cases are managed.
	; This means I need to manage a bunch of BRK, RTI, JSR, and RTS's, while making sure the stack pointer stays sane in the event of passing or failure.
	; If a JSR happens, the controller ports will be the operands. 
	; The controller ports have open bus in the upper 3 bits (controller 1 has 5 bits on famicom), which will leech off the value read from the opcode. (reading $4015 doesn't update the data bus)
	
	
	; Let's set up the BRK routine.
	LDA #$4C
	STA $600
	LDA #LOW(TEST_ImpliedDummyRead_BRKed)
	STA $601
	LDA #HIGH(TEST_ImpliedDummyRead_BRKed)
	STA $602
		
	LDX #0
TEST_ImpliedDummyRead_Loop:
	; loop
	STX <Copy_X
	LDA TEST_ImpliedDummyRead_OpsToTest, X
	SEI
	JSR TEST_ImpliedDummyRead_Check	; This is where the test occurs, using the current value of the A register as the opcode to check the behavior of.
	BEQ FAIL_ImpliedDummyRead2
	INC <ErrorCode
	LDX <Copy_X
	INX
	CPX #29	; this loops tests 29 opcodes.
	BNE TEST_ImpliedDummyRead_Loop

	;;; Test Y [Implied Dummy Reads]: Does cycle 6 of an RTS instruction perform a dummy read? (it should) ;;;

	JSR DisableRendering

	; You know, while we're here, let's check cycle 6 of RTS too!
	; Compared to the rest of the error codes in this test, this one will be real easy.
	LDA #HIGH(TEST_ImpliedDummyRead_PostRTS)
	PHA
	LDA #LOW(TEST_ImpliedDummyRead_PostRTS)
	PHA
	LDA #$3F
	PHA
	LDA #$FF
	PHA
	JSR DMASyncWith60 ; 50 cycles until DMA.
	LDA #$2C  ; 48 cycles until DMA
	LDX #0    ; 46 cycles until DMA
	LDY $2002 ; 42 cycles until DMA
	STA $2006 ; 38 cycles until DMA
	STX $2006 ; 34 cycles until DMA
	STX $2007 ; 30 cycles until DMA
	INX       ; 28 cycles until DMA
	STX $2007 ; 24 cycles until DMA
	STA $2006 ; 20 cycles until DMA
	LDX #0    ; 18 cycles until DMA
	STX $2006 ; 14 cycles until DMA
	LDA $2007 ; 10 cycles until DMA
	LDA <$00  ; 7  cycles until DMA
	RTS       ; 1  cycle  until DMA
	;         ; [The DMC DMA changes the data bus to $60]
	
TEST_ImpliedDummyRead_PostRTS:
	NOP
	; now we need to read from $2007 to see if the dummy read updated 'v'
	LDA $2007
	CMP #1
	BNE FAIL_ImpliedDummyRead2	
		
	JSR TEST_ImpliedDummyRead_RestoreRAM
	
	LDA #1
	RTS
;;;;;;;

FAIL_ImpliedDummyRead2:
	JMP FAIL_ImpliedDummyRead
	
TEST_ImpliedDummyRead_RestoreRAM:
	SEI
	LDA <ErrorCode
	PHA
	; Let's copy this value to somewhere that won't get overwritten.
	LDX #0
TEST_IDR_RestoreRAM_loop:
	LDA $700, X
	STA <$00, X
	INX
	BNE TEST_IDR_RestoreRAM_loop
	PLA
	STA <ErrorCode
	RTS
;;;;;;;
	
TEST_ImpliedDummyRead_OpsToTest:
	ASL A
	CLC
	LSR A
	CLI	; make sure no interrupts will happen, ha!
	DEY
	TXA
	TYA
	TXS
	INY
	DEX
	CLD
	ROL A
	SEC
	ROR A
	SEI
	TAY
	TAX
	CLV
	TSX
	INX
	SED
	NOP	
	PLP
	PLA
	PHP
	PHA	
	BRK
	RTI
	RTS
;;;;;;;
	
TEST_AddrMode_AbsIndex:
	;;; Test 1 [Absolute Indexed Wraparound]: Does LDA Absolute, X read from the expected address ;;;
	; Let's just start with crossing a page boundary, as I would be bewildered if an emulator could even make it this far without indexed LDAs working at all.
	LDA #$5A
	STA $680 ; Set up address $680
	LDX #$F0 ; Set up X
	LDA $590, X ; Read from address $680
	CMP #$5A ; Check if it was the correct address.
	BNE FAIL_AddrMode_AbsIndex
	INC <ErrorCode
	
	;;; Test 2 [Absolute Indexed Wraparound]: Wrapping around from address $FFFF to $0000 ;;;
	LDA #$5A
	STA <$50
	LDX #$51
	LDA $FFFF, X	; $FFFF + $51 = $0050
	CMP #$5A ; Check if it was the correct address.
	BNE FAIL_AddrMode_AbsIndex
	; Make sure it wasn't a fluke. (I don't know. You could somehow incorrectly implement a hypothetical address $10050, and it might just happen to hold $5A.)
	LDA #$A5
	STA <$50
	LDA $FFFF, X	; $FFFF + $51 = $0050
	CMP #$A5 ; Check if it was the correct address.
	BNE FAIL_AddrMode_AbsIndex
	INC <ErrorCode
	
	;;; Test 3 [Absolute Indexed Wraparound]: The same applies to indexing with Y ;;;
	LDY #$51
	LDA $FFFF, Y	; $FFFF + $51 = $0050
	CMP #$A5 ; Check if it was the correct address.
	BNE FAIL_AddrMode_AbsIndex
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_AddrMode_AbsIndex:
	JMP TEST_Fail

TEST_AddrMode_ZPgIndex:
	;;; Test 1 [Zero Page Indexed Wraparound]: Does LDA <ZeroPage, X read from the expected address ;;;
	LDA #$A5
	STA <$58	; We'll read from address $58 just to test if this instruction is working as expected, with no edge cases.
	LDX #8
	LDA #0
	LDA <$50, X ; read from address $58
	CMP #$A5	; compare with $A5
	BNE FAIL_AddrMode_ZPgIndex ; And fail the test if the expected value wasn't read.
	INC <ErrorCode

	;;; Test 2 [Zero Page Indexed Wraparound]: Indexing should always remain on the zero page. ;;;
	; For instance, suppose X = $20. LDA <$F0, X won't read from address $0110, rather, it will read from address $0010.
	STA <$00
	LDA #$5A
	STA $100
	LDX #1
	LDA <$FF, X
	CMP #$A5
	BNE FAIL_AddrMode_ZPgIndex
	INC <ErrorCode

	;;; Test 3 [Zero Page Indexed Wraparound]: This also applies to Zero Page with Y indexing. ;;;
	LDY #1
	LDX <$FF, Y
	CPX #$A5
	BNE FAIL_AddrMode_ZPgIndex
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_AddrMode_ZPgIndex
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_AddrMode_Indirect:
	;;; Test 1 [Indirect Addressing Wraparound]: Does JMP (indirect) move the program counter to the correct location? ;;;
	; I guess if it doesn't then the emulator would likely crash, huh?
	LDA #LOW(TEST_AddrMode_Indirect_Pass1)
	STA $500
	LDA #HIGH(TEST_AddrMode_Indirect_Pass1)
	STA $501
	LDX #0
	JMP [$0500]
	INX	; I don't know... I guess an emulator could just choose not to move the PC anywhere at all?
TEST_AddrMode_Indirect_Pass1:
	CPX #0
	BNE FAIL_AddrMode_Indirect
	INC <ErrorCode
	
	;;; Test 2 [Indirect Addressing Wraparound]: The Address bus wraps around the page when reading the low and high bytes with indirect addressing ;;;
	; Basically, if the indirect jump is at a page boundary, (address $5FF, for instance) the high byte will be read from the same page as the low byte.
	; So instead of reading $5FF and $600, it reads $5FF and $500.	
	LDY #0	; both X and Y are now zero.
	LDA #$60	; the opcode for RTS
	STA $580	; store at $580, where the upcoming indirect jump should move the PC.
	STA $681	; also store at 681. An incorrect emulation of the behavior tested here will move the PC to $680, where I will run INX, RTS.
	LDA #$E8	; the opcode for INX
	STA $680	; Store at $680, as mentioned above.
	; And now to set up the test.
	LDA #$80
	STA $5FF	; The low byte of the indirect jump is $80.
	LDA #5
	STA $500	; the correct indirect address is $580
	LDA #6
	STA $600	; while the incorrect address is $680
	JSR TEST_AddrMode_Indirect_Here ; RTS will move the PC back here after the test.
TEST_AddrMode_Indirect_Here: ; Yeah, this set up is a little cursed, but I wanted to use RTS at the locations in RAM instead of JMP.
	CPY #1
	BEQ TEST_AddrMode_Indirect_Next ; If this is executing after the RTS, this test won't need ran a second time.
	INY
	JMP [$05FF] ; If this jumps to $580, pass. if this jumps to $680, fail.	
TEST_AddrMode_Indirect_Next:
	CPX #01
	BEQ FAIL_AddrMode_Indirect
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;
	
FAIL_AddrMode_Indirect:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_AddrMode_IndIndeX:
	;;; Test 1 [Indirect Addressing, X Wraparound]: Does LDA (indirect, X) read from the expected address ;;;
	; Indirect addressing, X works like this:
	; The operand is a byte on the zero page. Add X to that address, the value of which will be the low byte of the target address of the instruction.
	; The following byte in memory will be the high byte of the target address.
	; For example, LDA ($50, X) would work like this: (Assume X = $10, address $60 has the value $00, and address $61 has the value $80)
	; Cycle 1: Read the opcode: $A1
	; Cycle 2: Read the operand: $50
	; Cycle 3: Dummy Read address $0050, and add X to this address.
	; Cycle 4: Read address $0060: $00
	; Cycle 5: Read address $0061: $80
	; Cycle 6: Read address $8000
	;
	; For my test, I'm going to start with something just as simple as that.
	; Address $580 will hold the value $5A
	LDA #$5A
	STA $580
	; and address $58 will be set up with a pointer to address $580
	LDA #$80
	STA <$58
	LDA #$05
	STA <$59
	; And now I set X to $08
	LDX #$08
	; And low we run the LDA instruction.
	LDA [$0050, X]
	; The result of which, should be the value at address $580
	CMP #$5A
	BNE FAIL_AddrMode_IndIndeX
	INC <ErrorCode

	;;; Test 2 [Indirect Addressing, X Wraparound]: The X indexing is confined to the zero page. ;;;
	; Set up $158 to point to address $680
	LDA #$80
	STA $158
	LDA #$06
	STA $159
	; Set X to $F0
	LDX #$F0
	; And low we run the LDA instruction.
	LDA [$0068, X]
	CMP #$5A
	BNE FAIL_AddrMode_IndIndeX
	INC <ErrorCode
	
	;;; Test 3 [Indirect Addressing, X Wraparound]: The Address bus wraps around the page when reading the low and high bytes with indirect addressing ;;;
	LDA #$80
	STA <$FF
	LDA #$05
	STA <$00
	LDA #$06
	STA $100
	; Set X to $00
	LDX #$00
	; And low we run the LDA instruction.
	LDA [$00FF, X]
	CMP #$5A
	BNE FAIL_AddrMode_IndIndeX
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_AddrMode_IndIndeX:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_AddrMode_IndIndeY:
	;;; Test 1 [Indirect Addressing, Y Wraparound]: Does LDA (indirect), Y read from the expected address ;;;
	; Indirect addressing, Y works like this:
	; The operand is a byte on the zero page, the value of which will be the low byte of the target address of the instruction.
	; The following byte in memory will be the high byte of the target address.
	; For example: LDA ($50), Y would work like this: (Assume Y= $20, address $50 has the value $F0, and address $51 has the value $80)
	; Cycle 1: Read the opcode: $B1
	; Cycle 2: Read the operand: $50
	; Cycle 3: Read address $0050: $F0
	; Cycle 4: Read address $0051: $80. Add Y to the low byte. The address bus is now pointing to $8010.
	; Cycle 5: Dummy Read address $8010. Fix the high byte of the address bus, since the Y indexing crossed a page boundary.
	; Cycle 6: Read from address $8110. (This cycle only occurs if the Y indexing crossed a page boundary.)
	;
	; For my test though, I'm just going to start with something simple.
	; Address $580 will hold the value $5A.
	LDA #$5A
	STA $580
	; and address $50 will be set up with a pointer to address $570
	LDA #$70
	STA <$50
	LDA #$05
	STA <$51
	; And now I set Y to $10
	LDY #$10
	; And low we run the LDA instruction.
	LDA [$0050], Y
	; The result of which, should be the value at address $580
	CMP #$5A
	BNE FAIL_AddrMode_IndIndeY
	INC <ErrorCode
	
	;;; Test 2 [Indirect Addressing, Y Wraparound]: The Y indexing is allowed to cross page boundaries. ;;;
	; Address $610 will hold the value $A5.
	LDA #$A5
	STA $610
	; and address $50 will be set up with a pointer to address $5F0
	LDA #$F0
	STA <$50
	LDA #$05
	STA <$51
	; And now I set Y to $20
	LDY #$20
	; And low we run the LDA instruction.
	LDA [$0050], Y
	; The result of which, should be the value at address $610
	CMP #$A5
	BNE FAIL_AddrMode_IndIndeY
	INC <ErrorCode
	
	;;; Test 3 [Indirect Addressing, Y Wraparound]: The Address bus wraps around the page when reading the low and high bytes with indirect addressing ;;;
	; LDA ($FF), Y works like this:
	; Cycle 1: Read the opcode: $B1
	; Cycle 2: Read the operand: $FF
	; Cycle 3: Read address $00FF:
	; Cycle 4: Read address $0000: (NOTE: This is NOT address $100. The high byte remains $00)
	; Cycle 5: etc.
	;
	; Address $610 will hold the value $5A.
	LDA #$5A
	STA $555
	; and address $FF will be set up with a pointer to address $555
	LDA #$55
	STA <$FF
	LDA #$05
	STA <$00
	; I also make sure address $100 is not #05
	LDA #$06
	STA $100 ; Address $655 should be $00, since that page gets cleared before hte test runs.
	; And now I set Y to $0
	LDY #$0
	; And low we run the LDA instruction.
	LDA [$00FF], Y
	; The result of which, should be the value at address $555, NOT the value at $655
	CMP #$5A
	BNE FAIL_AddrMode_IndIndeY	
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_AddrMode_IndIndeY:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_AddrMode_Relative:
	;;; Test 1 [Relative Addressing]: Branching from page $00 to page $FF ;;;
	LDA TEST_OpenBus_IRQRoutine,X ; Use the same routine as the [Open Bus] test IRQ. PLA 5 times, and JUMP to the fail condition.
	STA $600, X
	INX
	CPX #8
	BNE TEST_AddrMode_Relative	
	; Some emulators might implement this poorly, such that executing beyond address $FFFF crashes or maybe executes all zeroes? So let's set up the IRQ routine in case a BRK runs.
	; Let's first test by branching from the zero page. If the PC is somehow moving to a hypothetical Page -1, we could set up address $00 to be a BRK, in case it executes to it.
	LDA #$00
	STA <$00
	STA <$01
	STA <$02
	; Address $FFF9 has an RTS, so let's aim for there.
	LDA #$D0
	STA <$52
	LDA #$A5
	STA <$53
	JSR $0052	; This will branch to $FFF9, running an RTS. Otherwise, running a BRK.	
	INC <ErrorCode
	
	;;; Test 2 [Relative Addressing]: Branching from page $FF to page $00 ;;;
	LDA #$E6
	STA <$50
	LDA #$55
	STA <$51
	LDA #$80
	STA <$55
	JSR TEST_AddrMode_Relative_FFF5
	LDA <$55
	CMP #$81
	BNE FAIL_AddrMode_Relative
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_AddrMode_Relative:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_DecimalFlag:
	;;; Test 1 [The Decimal Flag]: The 6502 "Binary Coded Decimal" flag should not affect the ADC or SBC instructions on the NES ;;;
	; Despite the Decimal Flag existing, (BRK or PHP instructions will still set bit 3 of the value pushed depending on the state of this flag), it doesn't affect ADC or SBC.
	; So let's test that!
	SED
	; With the Decimal Flag set, we can run math, such as $55 - $16 = $39, despite the fact that that's not how hexadecimal numbers work.
	LDA #$55
	SEC
	SBC #$16
	; And if the decimal flag works, the result will be $39.
	; But remember, the decimal does NOT work on the NES. So the result should *actually* be the correct result of subtracting the two hexadecimal numbers, which is $3F.
	CMP #$3F
	BNE FAIL_DecimalFlag
	ADC #$16
	CMP #$56
	BNE FAIL_DecimalFlag
	INC <ErrorCode
	
	;;; Test 2 [The Decimal Flag]: Despite this flag not working, it still gets pushed in a PHP/BRK instruction ;;;
	PHP ; the decimal flag is set.
	PLA ; pull the processor stuff into the A register.
	AND #8 ; the Decimal flag is bit 3.
	BEQ FAIL_DecimalFlag
	CLD ; clear the decimal flag and do this again.
	PHP
	PLA
	AND #8
	BNE FAIL_DecimalFlag ; the Decimal flag is no longer set.
	; And that's pretty much it.
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_DecimalFlag:
	CLD
FAIL_BFlag:
	LDA #$40
	STA $4017
	JMP TEST_Fail

TEST_BFlag: 
	;;; Test 1 [The B Flag]: The "B flag" is set in the value pushed to the stack by by PHP ;;;
	PHP
	PLA
	STA <$50	; we'll get back to this one.
	AND #$10
	BEQ FAIL_BFlag
	INC <ErrorCode
	
	;;; Test 2 [The B Flag]: The "B flag" is set in the value pushed to the stack by by BRK ;;;
	; Set up the BRK routine
	LDA #$4C
	STA $600
	STA $700	; also set this up now for the NMI test.
	LDA #LOW(TEST_BFlag_BRK)
	STA $601
	LDA #HIGH(TEST_BFlag_BRK)
	STA $602
	BRK
TEST_BFlag_BRK:
	PLA ; pull off processor flags.
	STA <$51	; we'll get back to this one.
	PLA ; pull off the return address
	PLA ; ^
	LDA <$51
	AND #$10
	BEQ FAIL_BFlag ; the B flag should be set.
	INC <ErrorCode
	
	;;; Test 3 [The B Flag]: This emulator should be capable of running an IRQ before I run an IRQ test. ;;;
	LDA $4015 ; acknowledge any pending IRQs. (there shouldn't be one yet.)
	LDA #LOW(TEST_BFlag_BRK2)
	STA $601
	LDA #HIGH(TEST_BFlag_BRK2)
	STA $602
	SEI ; Set the interrupt flag to make sure the IRQ does not happen yet.
	LDA #0
	STA $4017 ; Set up the APU Frame Counter so an IRQ occurs in approximately 30,000 CPU cycles.
	JSR Clockslide_30000 ; stall for 30,000 CPU cycles.
	CLI ; Clear the interrupt flag, triggering the IRQ (after the first NOP. See [Interrupt Polling])
	NOP
	; The IRQ occurs here.
	NOP
	NOP
	SEI
	JMP TEST_Fail
	
TEST_BFlag_BRK2:
	LDA #$40
	STA $4017
	; this IRQ should set the interrupt flag, but better safe than sorry?
	SEI
	INC <ErrorCode
	
	;;; Test 4 [The B Flag]: The "B Flag" should not be set when processor flags get pushed by an IRQ ;;;
	PLA ; pull off processor flags.
	STA <$52	; we'll get back to this one.
	PLA ; pull off the return address
	PLA ; ^
	LDA <$52
	AND #$10
	BNE FAIL_BFlag ; the B flag should NOT be set.
	INC <ErrorCode
	
	;;; Test 5 [The B Flag]: The B Flag should not be set when processor flags get pushed by an NMI ;;;
	; we already set up $700 a while back.
	LDA #LOW(TEST_BFlag_NMI)
	STA $701
	LDA #HIGH(TEST_BFlag_NMI)
	STA $702
	JSR WaitForVBlank
	JSR Clockslide_20000
	JSR EnableNMI
TEST_BFlag_InfiniteLoop: ; just wait here for the NMI.
	JMP TEST_BFlag_InfiniteLoop ; if the NMI isn't implemented, then this test never could have even started, so don't worry about it.
TEST_BFlag_NMI:
	; this NMI should set the interrupt flag, but better safe than sorry?
	SEI
	JSR DisableNMI
	PLA ; pull off processor flags.
	STA <$53	; we'll get back to this one.
	PLA ; pull off the return address
	PLA ; ^
	LDA <$53
	AND #$10
	BNE FAIL_BFlag2 ; the B flag should NOT be set.
	INC <ErrorCode
	
	;;; Test 6, 7, 8, and 9 [The B Flag]: Bit 5 of the processor status is always set. ;;;
	LDX #0
TEST_BFlag_Bit5Loop:
	LDA <$50, X
	AND #$20
	BEQ FAIL_BFlag2
	INC <ErrorCode
	INX
	CPX #4
	BNE TEST_BFlag_Bit5Loop
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;
FAIL_BFlag2:
	LDA #$40
	STA $4017
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

FAIL_PPUReadBuffer:
	JSR ResetScroll
	JMP TEST_Fail
	
TEST_PPUReadBuffer:
	;;; Test 1 [PPU Read Buffer]: Reading from the PPU register at $2007 should work. ;;;
	; it is assumed that writing there works.
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDA #$5A
	STA $2007
	STA $2007
	STA $2007
	
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDA #0
	LDA $2007
	LDA $2007
	; this value should be $5A, even if the buffer isn't working.
	CMP #$5A
	BNE FAIL_PPUReadBuffer
	INC <ErrorCode
	
	;;; Test 2 [PPU Read Buffer]: Reading address $2007 should increment the "v" register. ;;;
	JSR ResetScrollAndWaitForVBlank
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDA #$00	; write 00, 01, 02, and 03 to the nametable.
	STA $2007	; ^
	LDA #$01	; ^
	STA $2007	; ^
	LDA #$02	; ^
	STA $2007	; ^
	LDA #$03	; ^
	STA $2007	; ^
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDA $2007	; this should put 0 in the buffer
	LDA $2007	; this should read 0 from the buffer, and put 1 in the buffer.
	LDA $2007	; this should read 1 from the buffer, and put 2 in the buffer.
	BEQ FAIL_PPUReadBuffer
	INC <ErrorCode

	;;; Test 3 [PPU Read Buffer]: There should be a 1-byte buffer when reading from $2007 ;;;
	CMP #1
	BNE FAIL_PPUReadBuffer
	INC <ErrorCode

	;;; Test 4 [PPU Read Buffer]: Reading from CHR ROM should use the buffer. ;;;
	JSR ResetScrollAndWaitForVBlank
	JSR SetPPUADDRFromWord
	.byte $00, $00
	LDA $2007 ; prep buffer with 00
	LDA $2007 ; read $00
	LDA $2007 ; read $3C from CHR ROM.
	CMP #$3C
	BNE FAIL_PPUReadBuffer
	INC <ErrorCode
	
	;;; Test 5 [PPU Read Buffer]: Writing to $2006 does not modify the buffer value. ;;;
	JSR ResetScrollAndWaitForVBlank
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDA $2007 ; Prep buffer with 00
	LDA $2007 ; Prep buffer with 01
	LDA #$00
	STA $2006
	STA $2006 ; Move v to $0000
	LDA $2007 ; read the value of $01 from the buffer.
	CMP #$01
	BNE FAIL_PPUReadBuffer2
	INC <ErrorCode
	
	;;; Test 6 [PPU Read Buffer]: Reading from Palette RAM should NOT use the buffer. ;;;
	; However, pre revision G PPUs are unable to read from palette RAM, instead just reading from the nametable under that address.
	JSR ResetScrollAndWaitForVBlank
	JSR SetPPUADDRFromWord ; Let's check for pre-revision-g behavior by having a known value at this address.
	.byte $2F, $01
	LDA #$5A
	STA $2007
	JSR SetPPUADDRFromWord
	.byte $3F, $01
	LDA $2007 ; read $2D
	LDA $2007 ; read $30
	CMP #$5A
	BEQ PaletteRAM_PreRevisionG ; Pre revision G behavior detected!
	CMP #$30
	BNE FAIL_PPUReadBuffer2
	INC <ErrorCode
	
	;;; Test 7 [PPU Read Buffer]: The value on the nametable at $2700 through $27FF should be put in the buffer when reading from palette RAM at $3F00 through $3FFF. ;;;
	JSR ResetScrollAndWaitForVBlank
	JSR SetPPUADDRFromWord
	.byte $2F, $00
	LDA #$5A
	STA $2007	; VRAM $2700 = $5A
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDA $2007 ; Prep buffer with 00
	LDA $2007 ; Prep buffer with 01
	LDA $2007 ; Prep buffer with 02
	LDA #$3F
	STA $2006
	LDA #$00
	STA $2006 ; Move v to $3F00
	LDA $2007 ; read from palette RAM (buffer is now read from VRAM $2700 = $5A)
	LDA #$00
	STA $2006
	STA $2006 ; Move v to $0000
	LDA $2007 ; Read $5A from the buffer.	
	CMP #$5A
	BNE FAIL_PPUReadBuffer2

	;; END OF TEST ;;
	JSR ResetScroll
	LDA #$41 ; Success code "G", referring to a revision G (or later) PPU.
	RTS
;;;;;;;
	
FAIL_PPUReadBuffer2:
	JSR ResetScroll
	JMP TEST_Fail
	
PaletteRAM_PreRevisionG:
	; Revision G PPUs added the ability to read from Palette RAM.
	; In order to prevent Pre-Revision-G PPUs from "failing" the test, we exit early.
	; However, we will write on screen that we didn't actually finish the test.
	LDA <RunningAllTests
	BNE PaletteRAM_PreRevG_SkipMSG
	JSR Print_PreRevGBehavior
	JSR PrintTextCentered
	.word $2370
	.byte " Missing reads from Palette RAM.", $FF
	; Automatically skip the Palette RAM Quirks test?
	;LDA #$FF
	;STA result_PaletteRAMQuirks
PaletteRAM_PreRevG_SkipMSG:
	LDA #$39 ; Success code "E", referring to a pre revision G ppu.
	RTS
;;;;;;;

CalculateDMADuration:
	                              ; sync the DMC DMA to occur in 50-N cycles.
	                              ; If N = 0, then this would land directly on the read from $4000.
	LDY #0                        ; Set Y to 0. The goal here is to calculate 'N' and store that in the Y register.
	JSR Clockslide_45             ; Basically, we loop CalculateDMADuration_Loop until the DMC DMA lands on the $4000 read,
CalculateDMADuration_Loop:        ; and every loop should land the DMC DMA 1 CPU cycle closer to the read from $4000.
	LDA $4000	                  ; +4
	BEQ CalculateDMADuration_End  ; +2
	                              ; 2+4+2+3 (+4 from the DMA) = 15 CPU cycles from these instructions.
	                              ; There are 576 cycles between each DMA with the chosen sample rate.
	                              ; 576 - 15 = 561
	                              ; if I stall for 560 cycles, I can read from open bus 1 cycle earlier in relation to the DMA each loop.
	JSR ClockslideFromWord        ; This stalls for 560 CPU cycles.
	.word 560                     ; Adding the +2 and +3 from the INY and JMP, we're ready for the next DMC DMA.
	INY	                          ; +2
	JMP CalculateDMADuration_Loop ;+3
CalculateDMADuration_End:         ; If branched here, Y holds the number of times we looped here, which is 'N', the number of CPU cycles we're trying to calculate.
	RTS                           ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

CycleClockBegin:
	JSR DMASync_50CyclesRemaining ; Sync the CPU with a DMC DMA in 50 cycles.
	                              ; 50 cycles until the target DMA.	
	LDA #$4E                      ; +2 cycles.
	STA $4010                     ; +4 cycles. Make this sample loop, and use the SECOND FASTEST DMC rate.
	JSR Clockslide_44             ; After the RTS, [DMC DMA takes 4 cycles]
	                              ; 572 more cycles until the next DMA.
	JSR Clockslide_500            ; 72 more cycles
	JSR Clockslide_50             ; 22 more cycles
	JSR Clockslide_16             ; 6 more cycles.
	RTS                           ; DMC DMA happens after this RTS.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CycleClockEnd:
	                         ; The current goal is to jump to CalculateDMADuration such that the DMC DMA inside that subroutine occurs 'N' CPU cycles before the first read from address $4000...
	                         ; ...where 'N' is the number of CPU cycles between returning from "CycleClockBegin" and reading the opcode of the JSR here (CycleClockEnd).
	                         ; 566-N cycles to go until the next DMA.
	SEI                      ; Prevent IRQ's anmd stuff. This takes 2 CPU cycles.
	JSR ClockslideFromWord   ; We need to jump to CalculateDMADuration with 56-N cycles remaining
	.word 508                ; Stall exactly long enough to make that happen.
	JSR CalculateDMADuration ; After returning, the Y register will hold the value of 'N'.
	RTS                      ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

CheckDMATiming:
	LDY #0                  ; Reset the Y register, in case we fail the timing test here.
	JSR CycleClockBegin     ; I'm specifically using this subroutine right now, not for "stopwatch" purposes, rather I'm just setting up the DMC DMA with the correct sample rate.
	JSR ClockslideFromWord  ; Stall until the DMC DMA would land on the read from $4000
	.word 569               ; (Stall for 569 cycles, since the sample rate is currently set to trigger DMC DMA's 576 cycles apart)
	LDA $4000               ; Read from open bus.
	BNE CheckDMATiming_Fail ; If we didn't read "00", just leave.
	JSR CycleClockBegin     ; Imagine a stopwatch starting the moment this JSR instruction returns.
	NOP                     ; For this example, we'll make this four cycles long.
	NOP                     ; We stall for four cycles.
	JSR CycleClockEnd       ; Now imagine the stop watch halts the moment this JSR instruction begins. Naturally, there's not actually a "stopwatch" that can arbitrarily start and stop whenever.
CheckDMATiming_Fail:        ; If your emulator hangs here, you might consider looking inside those subroutines.
	RTS                     ; If this worked, the Y register holds the number of CPU cycles consumed by those two NOP instructions.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

FAIL_DMCDMAPlusOAMDMA:
	LDA #0
	STA $4015	; stop the DMC from playing.
	JMP TEST_Fail

TEST_DMCDMAPlusOAMDMA:
	LDA <result_DMCDMASync_PreTest
	CMP #1
	BNE FAIL_DMCDMAPlusOAMDMA	
	;;; Test 1 [DMC DMA + OAM DMA]: This test relies on precise DMA timing in order to calculate how many cycles the DMA took. Let's test for that now. ;;;
	; Let's confirm this DMA timing subroutine of mine works on this emulator.
	JSR CheckDMATiming
	STY <$50
	CPY #4 ; 
	BNE FAIL_DMCDMAPlusOAMDMA
	INC <ErrorCode

	; Okay, so what is this test actually testing for?
	; When the OAM DMA runs, the OAM DMA stalls the CPU.
	; When the OAM DMA is running and a DMC DMA also occurs:
	; The DMC DMA takes priority on get cycles, and the OAM DMA takes priority on put cycles. However, the OAM DMA will need to run an alignment cycle after the DMC DMA get.
	; However, if the DMC DMA is halted, the OAM DMA keeps going. This results in the DMC DMA appearing to only take 2 cycles.
	; [OAM put]
	; [OAM get]
	; [DMC put (Halt), OAM put] Despite the DMC DMA occurring, since it's on a halt cycle, the OAM DMA keeps going.
	; [DMC get (Halt), OAM get] Despite the DMC DMA occurring, since it's on a halt cycle, the OAM DMA keeps going.
	; [DMC put, OAM put takes priority]
	; [DMC get] 
	; [OAM put, alignment cycle]
	; [OAM get]
	;
	; It's also worth noting, that if the DMC DMA halt cycle occurs on the OAM DMA halt cycle, both halt cycles happen at the same time.
	; And if both DMAs are halted, it's pretty much the same as a regular halt cycle, where it just reads from the current 6502 address bus,
	;
	; see https://www.nesdev.org/wiki/DMA#DMC_DMA_during_OAM_DMA
	
	LDX #0
	
	; If you fail this test, look around address $50 through $6F to see what your emulator is doing, and compare with the answer key below.

	
	; for this first loop, we want the DMA to occur at the beginning of the OAM DMA.
	; We should have a few DMC DMAs start occur before the OAM DMA, but each loop the DMC DMA will occur one cycle later in the loop than before.
TEST_DMCDMAPlusOAMDMA_Loop1:
	JSR DMASync_50CyclesRemaining	
	LDA #$4E			; +2 cycles.
	STA $4010			; +4 cycles. Make this sample loop, and use the SECOND FASTEST DMC rate.
	                    ; We're using the second fastest DMC rate, since we want the DMC DMA to occur at the end of the OAM DMA later in this test.
	JSR Clockslide_50	; [DMC DMA. + 4]
	; 566 more cycles until the next DMA.
	JSR Clockslide_500
	; 66 more cycles.
	TXA ; 64 more cycles.
	JSR Clockslide64_Minus_A ; A cycles until DMA.
	NOP
	
	LDA #2 ; 5+A cycles left.
	STA $4014

	TXA 
	JSR Clockslide37_Plus_A ; we ran a clockslide + A earlier, so to sync back up we need to run a clockslide - A.
	JSR Clockslide_500
	JSR Clockslide_29
	LDA <$00
	;56 cycles to go.
	JSR CalculateDMADuration
	STY <$50, X
	INX
	CPX #$10
	BNE TEST_DMCDMAPlusOAMDMA_Loop1
	; for this second loop, we want the DMC DMA to occur at the end of the OAM DMA.
	; basically, I removed 512 cycles from the pre STA $4014 code.
	LDX #0
TEST_DMCDMAPlusOAMDMA_Loop2:
	JSR DMASync_50CyclesRemaining	
	LDA #$4E			; +2 cycles.
	STA $4010			; +4 cycles. Make this sample loop, and use the SECOND FASTEST DMC rate.
	JSR Clockslide_40	; [DMC DMA. + 4]
	; 566 more cycles until the next DMA.
	; 66 more cycles.
	TXA ; 64 more cycles.
	JSR Clockslide64_Minus_A ; A cycles until DMA

	LDA #2 
	STA $4014

	TXA
	JSR Clockslide37_Plus_A ; we ran a clockslide + A earlier, so to sync back up we need to run a clockslide - A
	JSR Clockslide_400
	JSR Clockslide_50
	JSR Clockslide_19
	LDA <$00
	;56 cycles to go.
	JSR CalculateDMADuration
	STY <$60, X
	INX
	CPX #$10
	BNE TEST_DMCDMAPlusOAMDMA_Loop2

	;;; Test 2 [DMC DMA + OAM DMA]: Compare results with answer key ;;;
	LDX #0
TEST_DMCDMAPlusOAMDMA_Loop3:
	LDA <$50, X
	CMP TEST_DMCDMAPlusOAMDMA_AnswerKey, X
	BNE FAIL_DMCDMAPlusOAMDMA2
	INX
	CPX #$20
	BNE TEST_DMCDMAPlusOAMDMA_Loop3
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_DMCDMAPlusOAMDMA2:
	JMP FAIL_DMCDMAPlusOAMDMA

TEST_DMCDMAPlusOAMDMA_AnswerKey:
	.byte $04, $03, $04, $03, $04, $03, $02, $01, $02, $01, $02, $01, $02, $01, $02, $01
	.byte $02, $01, $02, $01, $02, $00, $01, $02, $03, $03, $04, $03, $04, $03, $04, $03

FAIL_ExplicitDMAAbort:
	JMP TEST_Fail


TEST_ExplicitDMAAbort:
	LDA <result_DMCDMASync_PreTest
	CMP #1
	BNE FAIL_ExplicitDMAAbort	
	;;; Test 1 [Explicit DMA Abort]: This test relies on precise DMA timing in order to calculate how many cycles the DMA took. Let's test for that now. ;;;
	JSR CheckDMATiming
	CPY #4 ; 
	BNE FAIL_ExplicitDMAAbort

	LDX #0
	
	; The explicit abort test is all about what happens to the DMC DMA if the DMC is disabled while the DMA is occurring.
	; If you fail this test, look around address $50 to see what your emulator is doing, and compare with the answer key below.

TEST_ExplicitDMAAbort_Loop1:
	JSR DMASync_50CyclesRemaining	
	LDA #$4E            ; +2 cycles.
	STA $4010           ; +4 cycles. Make this sample loop, and use the SECOND FASTEST DMC rate.
	JSR Clockslide_50   ; [DMC DMA. + 4]
	; 566 more cycles until the next DMA.
	JSR Clockslide_500
	; 66 more cycles.
	TXA ; 64 more cycles.
	JSR Clockslide64_Minus_A ; A cycles until DMA.
	NOP
	
	LDA #0
	STA $4015	; disable the DMA right as it is occurring.

	TXA
	JSR Clockslide37_Plus_A ; we ran a clockslide + A earlier, so to sync back up we need to run a clockslide - A.
	JSR Clockslide_500
	JSR Clockslide_23
	LDA <$00
	LDA #$10
	STA $4015
	JSR Clockslide_500
	JSR Clockslide_15
	;56 cycles to go.
	JSR CalculateDMADuration
	STY <$50, X
	INX
	CPX #$10
	BNE TEST_ExplicitDMAAbort_Loop1
	INC <ErrorCode

	;;; Test 2 [Explicit DMA Abort]: Compare results with answer key ;;;
	LDX #0
TEST_ExplicitDMAAbort_Loop2:
	LDA <$50, X
	CMP TEST_ExplicitDMAAbort_AnswerKey, X
	BNE FAIL_ExplicitDMAAbort
	INX
	CPX #$10
	BNE TEST_ExplicitDMAAbort_Loop2

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_ExplicitDMAAbort_AnswerKey:
	.byte $04, $04, $04, $04, $04, $04, $03, $04, $01, $01, $00, $00, $00, $00, $00, $00

FAIL_ImplicitDMAAbort:
	JMP TEST_Fail

TEST_ImplicitDMAAbort:
	LDA <result_DMCDMASync_PreTest
	CMP #1
	BNE FAIL_ImplicitDMAAbort	
	;;; Test 1 [Explicit DMA Abort]: This test relies on precise DMA timing in order to calculate how many cycles the DMA took. Let's test for that now. ;;;
	JSR CheckDMATiming
	CPY #4 ; 
	BNE FAIL_ImplicitDMAAbort
	INC <ErrorCode

	LDX #0
	
	; The implicit abort test is all about what happens if the reload DMA occurs very briefly after a load DMA on a 1-byte sample with looping disabled.
	; This results in a 1-cycle DMA.
	; If you fail this test, look around address $500 to see what your emulator is doing, and compare with the answer key below.

TEST_ImplicitDMAAbort_Loop1:
	JSR DMASync_50CyclesRemaining	
	LDA #$00
	STA $4015           ; disable the DMA.
	LDA #$0E			; +2 cycles.
	STA $4010			; +4 cycles. Make this sample stop looping, and use the SECOND FASTEST DMC rate.
	                    ; We're using the second fastest DMC rate, since I'm re-using code from TEST_DMCDMAPlusOAMDMA.
	JSR Clockslide_44	; [DMC DMA. + 4]
	; 566 more cycles until the next DMA.
	TXA ; 64 more cycles.
	JSR Clockslide64_Minus_A ; A cycles until DMA.
	JSR Clockslide_500
	; 66 more cycles.

	NOP
	
	LDA #$10
	STA $4015	; enable the DMA right as it is occurring.
	NOP
	NOP
	NOP
	TXA
	JSR Clockslide_500
	JSR Clockslide37_Plus_A ; we ran a clockslide + A earlier, so to sync back up we need to run a clockslide - A.
	JSR Clockslide_23
	LDA <$00
	LDA #$4E			; +2 cycles.
	STA $4010			; +4 cycles. Make this sample loop, and use the SECOND FASTEST DMC rate.
	LDA #$10
	STA $4015	; enable the DMA 
	JSR Clockslide_500
	NOP
	NOP
	;56 cycles to go.
	JSR CalculateDMADuration
	TYA
	STA $500, X
	INX
	CPX #$10
	BNE TEST_ImplicitDMAAbort_Loop1
	
	LDX #0

	; This loop will run a JSR instruction right after the test. And a DMA cannot happen on write cycles (pushing the PC to the stack)
	; Since this results in a single cycle with the RDY line low, this DMA will NOT occur when X = $B.
	; Unlike regular DMAs, that just get delayed by write cycles, this 1-cycle DMA will NOT occur if it would happen on a write cycle.
	; If you fail this test, look around address $520 to see what your emulator is doing, and compare with the answer key below.

TEST_ImplicitDMAAbort_Loop2:
	JSR DMASync_50CyclesRemaining	
	LDA #$00
	STA $4015           ; disable the DMA.
	LDA #$0E            ; +2 cycles.
	STA $4010           ; +4 cycles. Make this sample stop looping, and use the SECOND FASTEST DMC rate.
	JSR Clockslide_44   ; [DMC DMA. + 4]
	; 566 more cycles until the next DMA.
	TXA ; 64 more cycles.
	JSR Clockslide64_Minus_A ; A cycles until DMA.
	JSR Clockslide_500
	; 66 more cycles.

	NOP
	
	LDA #$10
	STA $4015	; enable the DMA right as it is occurring.

	TXA
	JSR Clockslide37_Plus_A ; we ran a clockslide + A earlier, so to sync back up we need to run a clockslide - A.
	JSR Clockslide_500
	JSR Clockslide_18
	LDA <$00
	LDA #$4E			; +2 cycles.
	STA $4010			; +4 cycles. Make this sample loop, and use the SECOND FASTEST DMC rate.
	LDA #$10
	STA $4015	; enable the DMA 
	JSR Clockslide_500
	JSR Clockslide_15
	;56 cycles to go.
	JSR CalculateDMADuration
	TYA
	STA $520, X
	INX
	CPX #$10
	BNE TEST_ImplicitDMAAbort_Loop2	
	
	; This third loop keeps the DMC looping behavior active.
	; This doesn't result in any implicitly aborted DMAs, but it can be used to highlight some incorrect DMA timing with your emulator.
	; If you fail this test, look around address $540 to see what your emulator is doing, and compare with the answer key below.
	
	LDX #0
TEST_ImplicitDMAAbort_Loop3:
	JSR DMASync_50CyclesRemaining	
	LDA #$00
	STA $4015           ; disable the DMA.
	LDA #$4E			; +2 cycles.
	STA $4010			; +4 cycles. Make this sample stop looping, and use the SECOND FASTEST DMC rate.
	JSR Clockslide_44	; [DMC DMA. + 4]
	; 566 more cycles until the next DMA.
	TXA ; 64 more cycles.
	JSR Clockslide64_Minus_A ; A cycles until DMA.
	JSR Clockslide_500
	; 66 more cycles.

	NOP
	
	LDA #$10
	STA $4015	; enable the DMA right as it is occurring.
	NOP
	NOP
	NOP
	TXA
	JSR Clockslide_500
	JSR Clockslide37_Plus_A ; we ran a clockslide + A earlier, so to sync back up we need to run a clockslide - A.
	JSR Clockslide_23
	LDA <$00
	LDA #$4E			; +2 cycles.
	STA $4010			; +4 cycles. Make this sample loop, and use the SECOND FASTEST DMC rate.
	LDA #$10
	STA $4015	; enable the DMA 
	JSR Clockslide_500
	LDA <$0
	;56 cycles to go.
	JSR CalculateDMADuration
	TYA
	STA $540, X
	INX
	CPX #$10
	BNE TEST_ImplicitDMAAbort_Loop3
	
	LDA $508
	CMP #04
	BEQ TEST_ImplicitDMAAbort_AlternateBehavior
	
	LDX #0
	;;; Test 2 [Implicit DMA Abort]: Compare results with answer key ;;;
TEST_ImplicitDMAAbort_KeyLoop1:
	LDA $500, X
	CMP TEST_ImplicitDMAAbort_Key1, X
	BNE FAIL_ImplicitDMAAbort2
	INX
	CPX #$10
	BNE TEST_ImplicitDMAAbort_KeyLoop1
	INC <ErrorCode
	LDX #0

	;;; Test 3 [Implicit DMA Abort]: Compare results with answer key ;;;
	; The 1-cycle DMA does not get delayed by a write cycle, instead it just doesn't occur at all.
TEST_ImplicitDMAAbort_KeyLoop2:
	LDA $520, X
	CMP TEST_ImplicitDMAAbort_Key2, X
	BNE FAIL_ImplicitDMAAbort2
	INX
	CPX #$10
	BNE TEST_ImplicitDMAAbort_KeyLoop2
	INC <ErrorCode
	LDX #0

	;;; Test 4 [Implicit DMA Abort]: Compare results with answer key ;;;
	; This is just another DMA test showing that the DMA cannot occur within 2 cycles of a previous DMC DMA.
TEST_ImplicitDMAAbort_KeyLoop3:
	LDA $540, X
	CMP TEST_ImplicitDMAAbort_Key3, X
	BNE FAIL_ImplicitDMAAbort2
	INX
	CPX #$10
	BNE TEST_ImplicitDMAAbort_KeyLoop3

	;; END OF TEST ;;
	LDA #0
	STA $4015
	LDA <RunningAllTests
	BNE TEST_ImplicitDMAAbort_SkipText2
	JSR WaitForVBlank
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $2390
	.byte "Implicit Abort Behavior 2", $FF
	JSR ResetScroll
TEST_ImplicitDMAAbort_SkipText2:
	LDA #9	; success code 2. (pre-1990 CPU)
	RTS
;;;;;;;

FAIL_ImplicitDMAAbort2:
	JMP FAIL_ImplicitDMAAbort
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TEST_ImplicitDMAAbort_AlternateBehavior:
	LDX #0

	;;; Test 2 [Implicit DMA Abort]: Compare results with answer key ;;;
TEST_ImplicitDMAAbort_AltLoop1:
	LDA $500, X
	CMP TEST_ImplicitDMAAbort_AltKey1, X
	BNE FAIL_ImplicitDMAAbort2
	INX
	CPX #$10
	BNE TEST_ImplicitDMAAbort_AltLoop1
	INC <ErrorCode
	LDX #0

	;;; Test 3 [Implicit DMA Abort]: Compare results with answer key ;;;
	; The 1-cycle DMA does not get delayed by a write cycle, instead it just doesn't occur at all.
TEST_ImplicitDMAAbort_AltLoop2:
	LDA $520, X
	CMP TEST_ImplicitDMAAbort_AltKey2, X
	BNE FAIL_ImplicitDMAAbort2
	INX
	CPX #$10
	BNE TEST_ImplicitDMAAbort_AltLoop2
	INC <ErrorCode
	LDX #0

	;;; Test 4 [Implicit DMA Abort]: Compare results with answer key ;;;
	; This is just another DMA test showing that the DMA cannot occur within 2 cycles of a previous DMC DMA.
TEST_ImplicitDMAAbort_AltLoop3:
	LDA $540, X
	CMP TEST_ImplicitDMAAbort_AltKey3, X
	BNE FAIL_ImplicitDMAAbort2
	INX
	CPX #$10
	BNE TEST_ImplicitDMAAbort_AltLoop3

	;; END OF TEST ;;
	LDA #0
	STA $4015
	LDA <RunningAllTests
	BNE TEST_ImplicitDMAAbort_SkipText
	JSR WaitForVBlank
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $2390
	.byte "Implicit Abort Behavior 1", $FF
	JSR ResetScroll
TEST_ImplicitDMAAbort_SkipText:
	LDA #5	; success code 1. (post-1990 CPU)
	RTS
;;;;;;;

TEST_ImplicitDMAAbort_Key1:
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $01, $01, $00, $00, $00, $00
TEST_ImplicitDMAAbort_Key2:
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $01, $00, $00, $00, $00, $00
TEST_ImplicitDMAAbort_Key3:
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $04, $04, $04, $04, $04, $04
	
TEST_ImplicitDMAAbort_AltKey1:
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $04, $04, $01, $01, $00, $00, $00, $00
TEST_ImplicitDMAAbort_AltKey2:
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $04, $04, $01, $00, $00, $00, $00, $00
TEST_ImplicitDMAAbort_AltKey3:
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $04, $04, $04, $04, $04, $04, $04, $04
	
TEST_RunSHASHS_AddrInitAXYFS:
	;.word TargetAddress
	;.byte Initial, A, X, Y, Flags, StackPointer
	;.word ResultAddress
	;.byte result, r_A, r_X, r_Y, r_Flags, r_StackPointer
	STA <$FF
	JSR CopyReturnAddressToByte0
	LDY #0
	LDX #0
TEST_RunSHASHS_PreLoop:
	LDA [$0000],Y
	STA <Test_UnOp_OperandTargetAddrLo,X
	INY
	INX
	CPX #16 ; Set up $28 through $2F
	BNE TEST_RunSHASHS_PreLoop
	; With the variables all set up, let's prep the test:
	JSR FixRTS
	LDX <Test_UnOp_ExpectedResultAddrLo
	JSR WriteFFOnEachPageOffsetX
	JSR TEST_UnOpRunTest
	LDX <Test_UnOp_ExpectedResultAddrLo
	JSR RestoreTestResultFromBehavior3
	; Evaluating the test.
	LDA <initialSubTest
	STA <ErrorCode
	JSR Test_UnOpSHASHS_Behavior3
	; If you made it this far, we passed this test!
	; (not necessarily the entire suite, but this specific test, at least)
	LDA UnOpTest_Opcode ; reset this value before the next test, assuming another one follows
	RTS
;;;;;;;

Test_UnOpSHASHS_Behavior3:
	LDX <Test_UnOp_ExpectedResultAddrLo
	JSR ANDByteOnEachPageOffsetX
	CMP <Test_UnOp_ValueAtAddressResult
	BNE FAIL_SHASHS3_Test ; Error code 1: The result at the expected address was incorrect
	INC <ErrorCode
	LDA <Copy_A
	CMP <Test_UnOp_CMP
	BNE FAIL_SHASHS3_Test ; Error code 2: The result of the A register was incorrect
	INC <ErrorCode
	LDX <Copy_X
	CPX <Test_UnOp_CPX
	BNE FAIL_SHASHS3_Test ; Error code 3: The result of the X register was incorrect
	INC <ErrorCode
	LDY <Copy_Y
	CPY <Test_UnOp_CPY
	BNE FAIL_SHASHS3_Test ; Error code 4: The result of the Y register was incorrect
	INC <ErrorCode
	LDA <Copy_Flags
	CMP <Test_UnOp_CM_Flags
	BNE FAIL_SHASHS3_Test ; Error code 5: The result of the flags were incorrect
	INC <ErrorCode
	LDA <Copy_SP2
	CMP <Test_UnOp_CPS
	BNE FAIL_SHASHS3_Test ; Error code 6: The result of the stack pointer was incorrect
	RTS ; Pass!
FAIL_SHASHS3_Test:
	PLA	; Pull of the Return Address
	PLA	;
	PLA
	PLA
	JMP TEST_Fail ; and fail the test.

ANDByteOnEachPageOffsetX:
	; The idea here is that all of these except for one have the value $FF.
	; Therefore, by the time we hit RTS, we read the value we're looking for in A.
	LDA #$FF
	AND <$00, X
	AND $100, X
	AND $200, X
	AND $300, X
	AND $400, X
	AND $500, X
	AND $600, X
	AND $700, X
	RTS
;;;;;;;

WriteFFOnEachPageOffsetX:
	; Initialize stuff for these "behavior 3" tests.
	; Oh hey wait- this overwrites page 4. That's not good.
	; But like- behavior 3 assumes that writing to page 4 is a possibility, so...
	LDA $400, X
	; Where would this never write to?
	STA $7FF ; Pretty sure I never use $FF as the address low byte.
	; This would also pollute page 3, the uninitialized RAM data.
	LDA $300, X
	STA $7FE
	
	LDA #$FF
	STA <$00, X
	STA $100, X
	STA $200, X
	STA $300, X
	STA $400, X
	STA $500, X
	STA $600, X
	STA $700, X
	RTS
;;;;;;;

RestoreTestResultFromBehavior3:
	LDA $7FF
	STA $400, X
	LDA $7FE
	STA $300, X
	RTS
;;;;;;;

TEST_SHS_Behavior3_9B
	PHA ; just used to prevent issues with the PLA in ErrorCodeF
	LDX #0
	JSR ANDByteOnEachPageOffsetX
	CMP #$FF
	BEQ FAIL_SHA_SHS_ErrorCodeF
	JMP TEST_SHS_Behavior3



TEST_SHA_Behavior3_93:
	LDA #$93
	PHA ; push the opcode. This just lets me re-use the upcoming code.
	
	LDA <RunningAllTests
	BNE TEST_SHA_JMPto_Behavior3
	
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22B0
	.byte " SHA Behavior 3", $FF
	JSR ResetScrollAndWaitForVBlank
TEST_SHA_JMPto_Behavior3:
	JMP TEST_SHA_Behavior3
	
FAIL_SHA_SHS_ErrorCodeF:
	PLA ; pull off the opcode of the test.
	LDA #$3E ; (Error code F) 
	RTS	
	
TEST_SHA_Behavior3_9F:
	LDA #$9F
	PHA ; push the opcode. This just lets me re-use the upcoming code.
	LDA <RunningAllTests
	BNE TEST_SHA_Behavior3
	
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22B0
	.byte " SHA Behavior 3", $FF
	JSR ResetScrollAndWaitForVBlank
	
TEST_SHA_Behavior3:
	; Okay, so your CPU decided to make this as difficult as possible by introducing a magic number into the ABH corruption.
	; When the SHA instruction's indexing crosses a page boundary, the typical result is `ABH = (ABH+1) & A`, or perhaps `ABH = (ABH+1) & A & X`.
	; However, it would appear this console's (or emulator's) result is actually `ABH = (ABH+1) & (A | MAGIC)`. Or maybe there's an X in there too, I have no idea.
	; and since it's impossible on an NROM cartridge to actually know exactly what address / mirror was specifically written to, we cannot know, nor make assumptions.
	; therefore, all we know is the low byte of the target address.
	; We're not actually able to calculate this "MAGIC" value, because we cannot actually know which address / mirror gets written to.
	; in other words, we're going to simply check $0xx, $1xx, $2xx, $3xx, $4xx, $5xx, $6xx, and $7xx after every test.

	; Final checks. If every one of these addresses ($000, $100, $200...) is still $FF, then fail the test.
	LDX #0
	JSR ANDByteOnEachPageOffsetX
	CMP #$FF
	BEQ FAIL_SHA_SHS_ErrorCodeF
	
	; The worst part about all of this is the magic number could cancel out the bitwise AND entirely, nullifying the ABH corruption, but *oh well*.
	; I guess if you didn't even implement the ABH corruption into your emulator you get to pass the SHA and SHS instructions, but I will judge you. Heh.
	PLA
	JSR TEST_UnOp_Setup; Set the opcode
	; This test for "behavior 3" differs from all know documentation, and is honestly annoying to work with, and was a nightmare to research.
	; Special thanks to SNS_Dominic for their Verilog research allowing us to discover there's a magic number affecting ABH.
	; Write: A & (X | Magic) & H
	; Hi = Hi & (X | Magic) ; NOTE: this magic number is not the same magic number used in the value written
	
	; We can not make any assumptions on what "magic" is. Therefore, X needs to always be FF.
	JSR TEST_RunSHASHS_AddrInitAXYFS
	.word $0555
	.byte $FF
	.byte $FF, $FF, $00, (flag_i), $80
	.word $0555
	.byte $06
	.byte $FF, $FF, $00, (flag_i), $80
	
	JSR TEST_RunSHASHS_AddrInitAXYFS
	.word $1D60
	.byte $FF
	.byte $03, $FF, $00, (flag_i), $80
	.word $0560
	.byte $02
	.byte $03, $FF, $00, (flag_i), $80
	
	; Now to make the high byte go unstable.
	JSR TEST_RunSHASHS_AddrInitAXYFS
	.word $1F50 ; $1E90 will be the operand.
	.byte $FF
	.byte $0A, $FF, $80, (flag_i | flag_c | flag_z | flag_v), $80
	.word $0750
	.byte $0A
	.byte $0A, $FF, $80, (flag_i | flag_c | flag_z | flag_v), $80
	; the high byte will only be ANDed with X (FF in this case)
	
	; And now to test if the value written is still ANDed with H if the cycle before the write had a DMA.
	PHA
	LDA #$20
	STA $0580
	LDA #Low(DMASync_50MinusACyclesRemaining)
	STA $0581
	LDA #High(DMASync_50MinusACyclesRemaining)
	STA $0582	
	LDA #$7
	STA <initialSubTest	; The following test will give error codes, 7, 8, 9, A, B, and C. Error code 7 is probably the only one that will show up.
	PLA
	
	JSR TEST_RunSHASHS_AddrInitAXYFS
	.word $0568
	.byte $5A
	.byte $8F, $FF, $00, (flag_i), $80
	.word $0568
	.byte $8F	; H isn't part of the equation anymore.
	.byte $8F, $FF, $00, (flag_i), $80
	
	;; END OF TEST ;;
	LDA #13	; Pass, "code 3"
	RTS
;;;;;;;

TEST_SHS_Behavior3:
	PLA
	LDA <RunningAllTests
	BNE TEST_SHS_Behavior3_Skip
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $22D0
	.byte " SHS Behavior 3", $FF
	JSR ResetScrollAndWaitForVBlank
TEST_SHS_Behavior3_Skip:
	
	LDA #$9B
	JSR TEST_UnOp_Setup; Set the opcode
	JSR TEST_RunSHASHS_AddrInitAXYFS
	.word $0555
	.byte $FF
	.byte $FF, $FF, $00, (flag_i), $FF
	.word $0555
	.byte $06
	.byte $FF, $FF, $00, (flag_i), $FF
	
	JSR TEST_RunSHASHS_AddrInitAXYFS
	.word $1D00
	.byte $FF
	.byte $03, $FF, $00, (flag_i), $ff
	.word $0500
	.byte $02
	.byte $03, $FF, $00, (flag_i), $03
	
	JSR TEST_RunSHASHS_AddrInitAXYFS
	.word $1F60 ; $1E90 will be the operand.
	.byte $FF
	.byte $0A, $FF, $80, (flag_i | flag_c | flag_z | flag_v), $5E
	.word $0760
	.byte $0A
	.byte $0A, $FF, $80, (flag_i | flag_c | flag_z | flag_v), $0A

	PHA
	LDA #$20
	STA $0580
	LDA #Low(DMASync_50MinusACyclesRemaining)
	STA $0581
	LDA #High(DMASync_50MinusACyclesRemaining)
	STA $0582	
	LDA #$7
	STA <initialSubTest	; The following test will give error codes, 7, 8, 9, A, B, and C. Error code 7 is probably the only one that will show up.
	PLA
	
	JSR TEST_RunSHASHS_AddrInitAXYFS
	.word $0568
	.byte $5A
	.byte $8F, $FF, $00, (flag_i), $9F
	.word $0568
	.byte $8F
	.byte $8F, $FF, $00, (flag_i), $8F

;; END OF TEST ;;
	LDA #13	; Pass "code 2"
	RTS
;;;;;;;

FAIL_ALERead:
	JSR WaitForVBlank
	JSR SetUpDefaultPalette
	JMP TEST_Fail

TEST_ALERead:
	;;; Test 1 [ALE + Read]: Verify sprite zero hits before running the actual test. ;;;
	
	JSR VerifySpriteZeroHits ; Use this subroutine to verify if sprite zero hits are working.
	BEQ FAIL_ALERead           ; And if they aren't, fail the test.
	INC <ErrorCode
	
	;;; Test 2 [ALE + Read]: Can a well-timed LDA $2007 corrupt a background's low-bit plane fetch? ;;;
	; The answer is yes!
	
	; Just a heads up, if you haven't passed the $2007 Stress Test, you probably won't pass this one.
	; Anyway, speaking of the $2007 Stress Test, I believe I said something about "Unstable Read Cadence" fetches.
	; I am specifically making a "stable" read cadence fetch here for the test, but keep in mind that not every situation would be stable.
	; In any case, here's what's going on.
	
	; This behavior was originally noticed in a rom called "boing2k7.nes" by Damian Yerrick.
	; https://forums.nesdev.org/viewtopic.php?p=62806#p62806
	; The only reason I'm running my version of the test so far to the right of the screen is because I'm attempting to recreate the conditions of that ROM.
	; In theory, if you pass this test, you should see the same effect in that ROM.
	
	; We start running `LDA $2007` on dot 214 of a scanline.
	; After the $2007 state machine runs, we will encounter an amusing edge case on dot 229.
	; Let's see what happens leading up to it:
	; On dot 227, ALE is set from both $2007 and the background read cadence.
	; - The background read cadence appears to take priority, so the address bus and octal latch are prepared with those values:
	; - The Pattern-Address-Register (PAR) determines we're going to read from $2FC7 for the attribute table read next cycle.
	; - So the Address bus is now $2FC7, and the octal latch is now $C7.

	; On dot 228, the background cadence reads from address $2FC7.
	; - This reads a value of $FF from the attribute table.
	; - Since the address bus and the data bus share 8 pins, all 14 of these pins would read $2FFF. This will be relevant next cycle.
	
	; On dot 229, both ALE and Read are set.
	; - Both ALE and Read are set, so the Octal Latch is put in a feedback loop.
	;   - The address bus is currently $2FFF, and ALE is set. So $FF goes into the octal latch. (It was already $FF)
	;   - But since we are also reading, we read from $2FFF, and get the value $FF, which goes on the data bus.
	;   - Since ALE is set, this vale ($FF) would then go back into the octal latch.
	;   - Which would then mean that we are reading from $2FFF... and so on.
	;   - I have strategically set this test up such that this unstable feedback loop is actually stable!
	;   - It has the value of $FF in the octal latch, and it reads $FF! Nothing to worry about.
	;   - But you can imagine how this feedback loop can be unstable if the values weren't both $FF.
	; - The Pattern-Address-Register (PAR) determines we're reading from address $0F03. (Row 3 of CHR $F0)
	; - So now the address bus is $0F03.
	; - Notably, the octal latch is still $FF. To be honest, I'm not sure why it wasn't updated to $03, but that's how it appears to work out when both ALE and Read are set.
	; - But wait! We need to update the read buffer, since we just read from $2007 and the Read line is set!
	; - The Octal Latch is $FF, so we read from address $0FFF. The PPU Address bus is now $0FFF, which will affect the read on the following ppu cycle.
	
	; On dot 230:
	; - The PAR address might be $0F03, but the octal latch is still $FF, so the read is actually from address $0FFF.
	; - So the low bit plane will be prepared with the value read from $0FFF ($FF).
	
	; And just like that, the shift register is set to %0000000011111111 despite the nametable being entirely translucent pixels.
	; Dots 241 through 248 will be drawn as a Palette 3, color 1.
	; And a sprite zero hit can detect this!

	JSR DisableRendering       ; Overwrite the background. This requires disabling rendering.
	JSR ClearNametable2_WithF0 ; CHR $F0 is another transparent tile, but I specifically wanted to grab from the $fx row of CHR data.
	JSR WriteToPPUADDRWithByte ; Update palette 3 so the artifact is visible.
	.byte $3F, $0D             ; Color 1 of palette 3
	.byte $21, $FF             ; Bright blue. (and terminator byte)
	JSR ResetScroll_2C00       ; Reset scroll to nametable 2.
	JSR SetUpSpriteZero        ; Set up sprite zero hit to collide with the artifact.
	.byte $02, $C0, $00, $F4   ; Scanline 3, X=$F4, CHR $C0 is a single pixel in this character's upper left corner.
	JSR Sync_ToLine0Dot1       ; Sync to dot 1 of scanline 0.
	
	JSR ClockslideFromWord
	.word 412
	
	LDA $2007             ; Read from $2007 to corrupt the background read cadence.
	NOP                   ; Wait a bit...
	NOP                   ; And a little bit more...
	LDA $2002             ; Read from $2002 to check if a sprite zero hit occurred.
	AND #$40              ; Mask away just the Sprite Zero Hit bit.
	BNE TEST_ALERead_Pass ; And if we detected it, pass the test. woo!
	
	; If we didn't, there's still a chance the test would pass, since there's a single alignment in which the timing is slightly different.
	; And now to check for alignment 3.
	INC $200 ; Move sprite zero down one scanline.

	JSR Sync_ToLine0Dot1     ; Sync to dot 1 of scanline 0.
	
	JSR ClockslideFromWord
	.word 526
	
	LDA $2007        ; Read from $2007 to corrupt the background read cadence.
	NOP              ; Wait a bit...
	NOP              ; And a little bit more...
	LDA $2002        ; Read from $2002 to check if a sprite zero hit occurred.
	AND #$40         ; Mask away just the Sprite Zero Hit bit.
	BEQ FAIL_ALERead ; If the hit did not occur, then fail the test.
	
TEST_ALERead_Pass:
	; You did it!
	
	;; END OF TEST ;;	
	
	JSR DisableRendering
	JSR WaitForVBlank
	JSR SetUpDefaultPalette

	LDA #1
	RTS
;;;;;;;

FAIL_HybridAddresses:
	JMP TEST_Fail

TEST_HybridAddresses:

	;;; Test 1 [Hybrid Addresses]: Verify sprite zero hits before running the actual test. ;;;

	JSR VerifySpriteZeroHits ; Use this subroutine to verify if sprite zero hits are working.
	BEQ FAIL_HybridAddresses; And if they aren't, fail the test.
	INC <ErrorCode

	;;; Test 2 [Hybrid Addresses]: Can a well-timed STA $2006 corrupt a nametable fetch? ;;;
	; The answer shouldn't surprise you at this point, because it is yes.
	
	; If you have made it passed the ALE + Read test, then I assume you have implemented proper 2-cycle-long-reads with the PPU.
	; To make a long story short, if the write to $2006 goes through at the right time, the high byte will be determined by new value of the v register,
	; and the low byte will be determined by the octal latch set on the previous cycle.
	
	JSR WriteToPPUADDRWithByte    ; 
	.byte $2F, $19                ; Address $2F19
	.byte $CA, $FF                ; CHR $CA, (a single pixel on row 2) followed by the terminator byte.
	
	JSR ResetScroll_2C00
	
	JSR SetUpSpriteZero      ; A single pixel, (scanline 4, dot 200)
	.byte $03, $C0, $00, $C8 ;
	
	JSR Sync_ToLine0Dot1     ; Sync to dot 1 of scanline 0.
	JSR ClockslideFromWord   ; stall 504 CPU cycles.
	.word 504 
	LDA #$2F
	STA $2006
	LDA #0
	STA $2006
	
	; Okay, what happens here?
	; In this case, the moment the write to $2006 updates the v register, the PPU Address bus was $2C19
	; This was on the second cycle of an 8-cycle read of the background, so under normal conditions, we would read from address $2C19.
	; Keep in mind, that the address bus is updated *every ppu cycle*. The upper 6 bits are updated as well before the read occurs.
	; Since the upper 6 bits for the nametable fetch are based on the v register, updating v will change the upper 6 bits. 
	; In this case, the high byte is using the new value of v (which is $2F), but the low byte is using the octal latch. (which is $19)
	; Since the values written to v would result in address $2F00, and the octal latch is $19, the "hybrid address" is $2F19, and that's where we read from for this nametable fetch.
	; And of course, that leads to a sprite zero hit.

	JSR WaitForVBLSpriteZeroHit   ; Wait for vblank and load A with $2002.6
	BNE TEST_HybridAddresses_Pass ; Pass the test if the sprite zero hit occurred. Otherwise, check for alignment 2's timing.
	
	; If the console is in alignment 2, then I need to run the test one scanline later.
	; This is the exact same test, but on scanline 5 instead.
	
	INC $200 ; Move sprite zero down one scanline.
	
	JSR Sync_ToLine0Dot1     ; Sync to dot 1 of scanline 0.
	JSR ClockslideFromWord   ; stall 504 CPU cycles.
	.word 618 
	LDA #$2F
	STA $2006
	LDA #0
	STA $2006

	JSR WaitForVBLSpriteZeroHit   ; Wait for vblank and load A with $2002.6
	BEQ FAIL_HybridAddresses ; Pass the test if the sprite zero hit occurred.

TEST_HybridAddresses_Pass

	;; END OF TEST ;;	

	LDA #1
	RTS
;;;;;;;


FrozenOAM2Inc_OAM:
	.byte $C1, $24, $00; $FF
	; becomes $C1, $C1, $C1, $C1
	
FrozenOAM2Inc_OAM2:
	.byte $C2, $24, $00; $FF
	; becomes $C2, $C2, $C2, $C2

TEST_FrozenOAM2Inc:

	;;; Test 1 [Frozen OAM2 Increment]: Verify sprite zero hits before running the actual test. ;;;

	JSR VerifySpriteZeroHits ; Use this subroutine to verify if sprite zero hits are working.
	BEQ FAIL_FrozenOAM2Inc; And if they aren't, fail the test.
	INC <ErrorCode

	;;; Test 2 [Frozen OAM2 Increment Flag]: Does the "OAM2 Overflowed" flag prevent the OAM2 Address from incrementing during Sprite Fetch?. ;;;
	; When OAM2 is full, the PPU prevents further increments of the OAM2 Address, so the OAM2 Address is frozen at index 0.
	; This flag that prevents the OAM2 Address from incrementing (The "OAM2 Overflowed" flag) is cleared if rendering is enabled during dots 63, 255, and 339.
	; So if OAM2 is full and rendering is disabled, then re-enabled on (or after) dot 256, the sprite fetch stage will continuously read from index 0 of OAM2 for every object.

	; In this example, OAM2 will be:
	; C1 24 00 FF C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0 C0
	; But due to the "OAM2 Overflowed" flag, the data will be processed as if it was:
	; C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1 C1
	
	; Set up primary OAM:
	LDX #0
TEST_FrozenOAM2Inc_OAMLoop:
	LDA FrozenOAM2Inc_OAM, X
	STA $200, X
	INX
	CPX #$03
	BNE TEST_FrozenOAM2Inc_OAMLoop
	LDA #$FF
TEST_FrozenOAM2Inc_OAMLoop2:
	STA $200, X
	INX
	CPX #$E4
	BNE TEST_FrozenOAM2Inc_OAMLoop2
	LDA #$BF
TEST_FrozenOAM2Inc_OAMLoop3:
	STA $200, X
	INX
	BNE TEST_FrozenOAM2Inc_OAMLoop3	
	; Set up the nametable for the sprite zero hit:
	
	JSR DisableRendering
	JSR ClearNametable2_With24
	JSR SetPPUADDRFromWord
	.byte $2F, $18
	LDA #$CB
	STA $2007
	JSR ResetScroll_2C00

	; Sync to a specific dot
	JSR Sync_ToLine0Dot1 ; This also performs the OAM DMA with page 2.
	; Wait for Scanline $C2, where we evaluate OAM, and disable rendering after OAM1 is completely evaluated.
	JSR ClockslideFromWord
	.word 22126
	LDA #0
	STA $2001 ; Disable rendering on dot 242 of scanline 194.
	; NOTE: This avoids OAM corruption since the OAM Address was 0.
	JSR Clockslide_200
	JSR Clockslide_26
	LDA #$1E
	STA $2001	
	; NOTE: Rendering is enabled on dot 256, but the PPU's vertical scroll is NOT incremented.
	; And just like that, the "Freeze OAM2 Increment Flag" is still raised, so only OAM2[0] is read for the entirety of sprite fetch.
	
	JSR Clockslide_100
	LDA $2002
	AND #$40
	BEQ FAIL_FrozenOAM2Inc
	
	INC <ErrorCode
	BNE TEST_FrozenOAM2Inc_Cont
	
FAIL_FrozenOAM2Inc:
	JMP TEST_Fail
	
TEST_FrozenOAM2Inc_Cont:
	;;; Test 3 [Frozen OAM2 Increment Flag]: The Freeze OAM2 Increment Flag is raised any time the OAM2 address overflows. ;;;
	; We're going to test this by making the OAM2 address overflow during sprite fetch, (which happens every scanline under normal execution on dot 321) and then disable rendering until next sprite fetch.
	; The result is OAM2 reading the value $C2 for every step of Sprite Fetch.
	JSR ClearPage2
	LDX #0
TEST_FrozenOAM2Inc2_Loop:
	LDA FrozenOAM2Inc_OAM2, X
	STA $200, X
	INX
	CPX #$03
	BNE TEST_FrozenOAM2Inc2_Loop
	
	JSR WaitForVBlank ; avoid palette corruption.
	JSR DisableRendering
	JSR ClearNametable2_With24
	JSR SetPPUADDRFromWord
	.byte $2F, $18
	LDA #$CC
	STA $2007
	JSR ResetScroll_2C00
	
	; Sync to a specific dot
	JSR Sync_ToLine0Dot1 ; This also performs the OAM DMA with page 2.
	; Wait for Scanline $C2, where we evaluate OAM, and disable rendering after OAM1 is completely evaluated.
	JSR ClockslideFromWord
	.word 22381
	
	LDA #0
	STA $2001 ; Disable rendering on dot 325 of scanline 196
	
	JSR ClockslideFromWord
	.word 312
	
	LDA #$1E
	STA $2001 ; Enable rendering on dot 256 scanline 199
	
	JSR Clockslide_100
	LDA $2002
	AND #$40
	BEQ FAIL_FrozenOAM2Inc2
	INC <ErrorCode

	;;; Test 4 [Frozen OAM2 Increment Flag]: This one is pretty much just a false-positive prevention. ;;;
	; Just making sure you aren't freezing the OAM2 Increment at a time where you shouldn't be.

	JSR Sync_ToLine0Dot1 ; This also performs the OAM DMA with page 2.
	JSR ClockslideFromWord
	.word 22386
	
	LDA #0
	STA $2001 ; Disable rendering on dot 340 of scanline 196. (OAM2 address will still be reset to $00, also clearing the OAM2 Overflow flag)
	
	JSR ClockslideFromWord
	.word 307
	
	LDA #$1E
	STA $2001 ; Enable rendering on dot 256 scanline 199
	; The OAM2 Overflowed flag is NOT set, so this test does NOT trigger a sprite zero hit.
	
	JSR Clockslide_100
	LDA $2002
	AND #$40
	BNE FAIL_FrozenOAM2Inc2

	;; END OF TEST ;;	

	LDA #1
	RTS
;;;;;;;
	
FAIL_FrozenOAM2Inc2:
	JMP TEST_Fail
	
MisalignedOAM2_OAM:
	.byte $00, $01, $02, $03
	.byte $01, $21, $22, $23
	.byte $02, $41, $42, $43
	.byte $03, $61, $62, $63
	.byte $04, $81, $82, $83
	.byte $05, $A1, $A2, $A3
	.byte $06, $C1, $C2, $C3
	.byte $07, $E1, $E2, $E3
	
MisalignedOAM2RevE:
	JMP Stress2004_RevE
	
FAIL_MisalignedOAM2Addr:
	JMP TEST_Fail
	
TEST_MisalignedOAM2Addr:
	;;; Test 1 [Misaligned OAM2 Address]: Verify sprite zero hits before running the actual test. ;;;
	JSR VerifySpriteZeroHits ; Use this subroutine to verify if sprite zero hits are working.
	BEQ FAIL_MisalignedOAM2Addr; And if they aren't, fail the test.
	INC <ErrorCode
	
	;;; Test 2 [Misaligned OAM2 Address]: Verify OAMDATA is readable ;;;

	JSR OAMDATA_Check
	BEQ MisalignedOAM2RevE
	INC <ErrorCode

	;;; Test 3 [Misaligned OAM2 Address]: Reading from $2004 during dots 321 through 340 (under normal behavior) will read from index 0 of OAM2 ;;;

	JSR ClearPage2 ; Overwrite page 2 with all FFs
	LDA #$5A       ; Write $5A to the final Y position in primary OAM.
	STA $2FC

	JSR Sync_ToLine0Dot1
	JSR Clockslide_100
	NOP
	NOP
	LDA $2004 ; Read on dot 324. (The opcode is read on dot 313)
	
	CMP #$5A ; Check if it was index 0 of OAM2.
	BNE FAIL_MisalignedOAM2Addr
	INC <ErrorCode

	;;; Test 4 [Misaligned OAM2 Address]: Verify accurate OAM2Address behavior ;;;
	; Ideally I would test this by triggering a sprite zero hit, formed by enabling rendering on dot 256 or 257, with the OAM2 Address non-zero at the time...
	; But alas, that has clock alignment specific instability.
	; So instead, I'll fill OAM2, disable rendering between dots 320 and 340, re-enable rendering during the following sprite fetch, and then read from $2004 between dots 320 and 340.
	; Typically, that range reads from index 0 of OAM2, but since we misaligned the OAM2 Address, this time it will not.
	
	; OAM2 should be [00, 01, 02, 03, 01, 21, 22, 23, 02, 41, 42, 43, 03, 61, 62, 63, 04, 81, 82, 83, 05, A1, A2, A3, 06, C1, C2, C3, 07, E1, E2, E3]
	; We disable rendering on dot 268, when the OAM2 Address was $07. (pointing to the value of $23)
	; Then we enable rendering on dot 286, where the OAM2 address is still $07.
	; By the time we finish sprite fetch, due to the 18 missing dots, the OAM2 Address has only incremented to $18, where we can ten read the value of $06 from $2004.
	
	; NOTE: There are certainly ways you can be emulating the OAM2 Address incorrectly, yet still pass this test.
	; As mentioned above, the ideal method for testing this (with a sprite zero hit) is unstable on certain cpu/ppu clock alignments.
	; Hence the significantly more lenient test I present below.
	; Since I'm unable to create a more strict version of this test, it is up to you to recognize if your emulator is actually implementing this correctly.
	
	
	LDX #$1F
TEST_MisalignedOAM2_Loop:
	LDA MisalignedOAM2_OAM, X
	STA $200, X
	DEX
	BPL TEST_MisalignedOAM2_Loop

	JSR Sync_ToLine0Dot1
	
	JSR ClockslideFromWord
	.word 877
	
	LDA #0
	LDX #$1E
	STA $2001 ; disable on dot 268
	NOP
	STX $2001 ; enable on dot 286
	JSR Clockslide_12
	LDA $2004

	CMP #$06
	STA <$50
	BNE FAIL_MisalignedOAM2Addr

	LDA #1
	RTS
;;;;;;;	
	
TEST_APURegActivation_Finale:
	LDA #0
	STA $4015
	; The controller ports might not have been visible by the OAM DMA, but did the controller ports get clocked?
	; This used to be an error code, but different consoles behave differently, so let's just print if it did or not.
	LDA #0
	STA <dontSetPointer ; prep this, since we're drawing stuff.
	LDA $4016
	LDA $4016	; it is assumed the B button is not pressed during the test.
	LSR A
	BCS TEST_APURegActivation_ConflictClocked	
	; And the controller ports were NOT clocked here!
	LDA <RunningAllTests
	BNE TEST_APURegActivation_Res1
	JSR PrintTextCentered
	.word $2350
	.byte "OAM DMA Bus Conflict no Clock", $FF
	JSR ResetScroll
TEST_APURegActivation_Res1:
	LDA #5 ; Success Code 1
	RTS
	
TEST_APURegActivation_ConflictClocked:
	; Bingo! Look at that. The controller ports *were* clocked, but did not appear in OAM!
	LDA <RunningAllTests
	BNE TEST_APURegActivation_Res2
	JSR PrintTextCentered
	.word $2350
	.byte "OAM DMA Bus Conflict Clocks", $FF
	JSR ResetScroll
TEST_APURegActivation_Res2:
	LDA #9 ; Success Code 2
	RTS
;;;;;;;
	
PressStartToContinue:
	JSR ReadController1
	LDA <controller_New
	AND #$10
	BEQ PressStartToContinue_End
	JSR SetUpDefaultPalette
	JSR DisableNMI
	JSR DisableRendering
	JSR ClearNametable
	LDX #$EF ; Due to some tests modifying the stack pointer, it's convenient to put it at EF instead of FF.
	TXS		 ; This prevents some tests where the resulting stack pointer is 00 from pushing data, and overwriting the bottom of the stack.
	JMP ReloadMainMenu
PressStartToContinue_End:
	RTI
;;;;;;;
	
	.bank 3
	.org $E000

TEST_ControllerClocking_Strobe:
	LDA #1
	STA $4016 ; write 1 to $4016 to strobe the controllers.
	LSR A
	STA $4016 ; Write 0 to $4016 to finish strobing the controller.
	RTS
;;;;;;;

TEST_ControllerClocking_JMP_Famicom:
	JMP TEST_ControllerClocking_FamicomBehavior

FAIL_ControllerClocking:
	JMP TEST_Fail

TEST_ControllerClocking:
	LDA #0
	STA $4015	; This shouldn't be running right now anyway, but better safe than sorry.
	;;; Test 1 [Controller Clocking]: Reading $4016 more than 8 times will always result in bit 0 being set to 1 ;;;
	; Please don't hold DPad Right during this test.
	JSR TEST_ControllerClocking_Strobe
	JSR ReadControllerInto50_and_A
	; Controller 1 was just read 8 times.
	LDA $4016 ; Reading it a ninth time (and any further times) should always have a 1 in bit 0.
	AND #1
	BEQ FAIL_ControllerClocking
	LDA $4016 ; Read it a tenth time just to be sure.
	AND #1
	BEQ FAIL_ControllerClocking
	INC <ErrorCode
	
	;;; Test 2 [Controller Clocking]: Reading $4016 while the controllers are being strobed does not update the shift register inside the controller. ;;;
	; The shift register is constantly being reloaded while it is strobed, so until clearing the strobe, the shift register always returns the A button.
	; This test will fail if ANY button other than A is being pressed. Do not press any other buttons during this test, thanks. :)

	STA $4016 ; A=1, strobe the controller.
	LDX #8
TEST_ControllerClocking_Strobedloop:
	LDA $4016
	DEX
	BNE TEST_ControllerClocking_Strobedloop
	STX $4016 ; unstrobe the controller.
	LDA $4016 ; read A.
	LDX #1
TEST_ControllerClocking_2Strobedloop:
	LDA $4016
	INX
	AND #$01
	BEQ TEST_ControllerClocking_2Strobedloop
	CPX #9
	BNE FAIL_ControllerClocking
	INC <ErrorCode

	;;; Test 3 [Controller Clocking]: SLO Absolute, X works in this emulator ;;;
	; This upcoming test requires SLO to be implemented, so let's confirm it works.
	JSR TEST_SLO_1F
	LDX #3
	STX <ErrorCode
	CMP #1
	BNE FAIL_ControllerClocking
	INC <ErrorCode

	;;; Test 4 [Controller Clocking]: What happens on two consecutive read cycles from $4016? ;;;
	; There are actually 2 outcomes here.
	; Famicom: The controller gets clocked twice.
	; NES / AV Famicom: The controller is not clocked on consecutive reads from $4016.
	JSR TEST_ControllerClocking_Strobe
	LDX #0
	LDA $4016 	; We need the make sure the dummy write to $4016 doesn't have bit 1 set. So uh... don't press B during this test either. Thanks.
	.byte $1F	; SLO Absolute, X
	.word $4016 ; Double-Read address $4016
	; Let's see how many times this instruction clocked the controllers
TEST_ControllerClocking_Loop1:
	LDA $4016
	AND #1
	BNE TEST_ControllerClocking_ExitLoop1
	INX
	BNE TEST_ControllerClocking_Loop1
TEST_ControllerClocking_ExitLoop1:
	; How many times did this loop before reading a 1 in bit 0?
	CPX #5
	BMI FAIL_ControllerClocking ; This should loop a minimum of 6 times.
	BEQ TEST_ControllerClocking_JMP_Famicom ; If it looped 6 times, it had famicom behavior.
	; Otherwise, NES / AV Famicom behavior.
	INC <ErrorCode
	
	;;; Test 5 [Controller Clocking]: The double-read will always read the same value as the first read. (on a NES / AV Famicom) ;;;
	JSR TEST_ControllerClocking_Strobe
	LDX #7
TEST_ControllerClocking_Loop2:
	LDA $4016 ; Read from $4016 7 times.
	DEX
	BNE TEST_ControllerClocking_Loop2
	; X is now zero.
	.byte $1F	; SLO Absolute, X
	.word $4016 ; Double-Read address $4016
	AND #2		; If the double read picked up the ninth value of the shift register, then you fail the test.
	BNE FAIL_ControllerClocking
	INC <ErrorCode

	;;; Test 6 [Controller Clocking]: The DMC DMA can clock the controller. ;;;
	; This is pretty much the exact same thing as the [DMA + $4016] test
	JSR DMASync_50CyclesRemaining
	JSR TEST_ControllerClocking_Strobe ; +6 +2 +4 +2 +4 +6 = 24 CPU cycles.
	JSR Clockslide_23
	; 3 cycles until the DMA
	LDA $4016
	; put : halt cycle. Read $4016.
	; get : halt cycle. Read $4016. (Consecutive read, so this does not clock the controller.)
	; put : dummy read. Read $4016. (Consecutive read, so this does not clock the controller.)
	; get :             Read sample address. (Also bus conflict with $4000, but that won't affect anything since reading that address is all open bus.)
	; LDA $4016 :       Read $4016. (Non-consecutive, so this clocks again.)
	
	; X is zero.
TEST_ControllerClocking_Loop3:
	LDA $4016
	AND #1
	BNE TEST_ControllerClocking_Exit3
	INX
	BNE TEST_ControllerClocking_Loop3
TEST_ControllerClocking_Exit3:
	CPX #6
	BNE FAIL_ControllerClocking2
	INC <ErrorCode

	;;; Test 7 [Controller Clocking]: The DMC DMA bus conflicting with $4016 counts as a consecutive read, so LDA $4016 would only end up clocking once in that situation. ;;;
	JSR TEST_ControllerClocking_Strobe
	JSR DMASync_50CyclesRemaining
	LDA #4		;+2
	STA $4013	;+4 sample length = #4 * 16 + 1 = 65 (or $41 in hex)
	LDA #$BF	;+2
	STA $4012	;+4 Sample address is $FFC0
	LDA #$4F	;+2
	STA $4010	;+4 fastest rate. (also loop, so it refreshes the address and length)
	LDX #$0	;+2
	JSR ClockslideFromWord
	.word 456
	; Next DMA in 4 cycles
TEST_ControllerClocking_Loop4: ; DMA every 432 CPU cycles.
	JSR ClockslideFromWord
	.word 421
	INX	; +2   Increment X for the next loop.
	CPX #$16 ; +2   If X = $40, we exit the loop.
	BNE TEST_ControllerClocking_Loop4 ; +3 if looping. +2 if not. (total outside the clockslide = 29. 432-29 = 403)
	; Next DMA in 3 cycles.
	LDA $4016
	; put : halt cycle. Read $4016.
	; get : halt cycle. Read $4016. (Consecutive read, so this does not clock the controller.)
	; put : dummy read. Read $4016. (Consecutive read, so this does not clock the controller.)
	; get :             Read sample address. (Also bus conflict with $4016, which is yet another consecutive read.)
	; LDA $4016 :       Read $4016. (Consecutive read, since the bus conflict also read from $4016, so this does not clock the controller.)
	LDX #0
TEST_ControllerClocking_Loop5:
	LDA $4016
	AND #1
	BNE TEST_ControllerClocking_Exit5
	INX
	BNE TEST_ControllerClocking_Loop5
TEST_ControllerClocking_Exit5:
	CPX #7 ; This will loop 7 times before reaching the end of the shift register.
	BNE FAIL_ControllerClocking2	
	BEQ TEST_ControllerClocking_Continue
	
FAIL_ControllerClocking2:
	JMP TEST_Fail

TEST_ControllerClocking_Continue:
	
	;; END OF TEST ;;
	LDA <RunningAllTests
	BNE TEST_ControllerClocking_SkipText
	JSR WaitForVBlank
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $2370
	.byte "  $4016 Double-Read like NES  ", $FF
	JSR ResetScroll
TEST_ControllerClocking_SkipText:
	LDA #5 ; success code 1 (NES / AV Famicom)
	RTS
;;;;;;;

TEST_ControllerClocking_FamicomBehavior:
	; If this console or emulator is showing Famicom behavior, there's no need to test further, as the remaining tests are all about consecutive reads not clocking the controller.
	; But on a famicom, the consecutive reads *do* clock a controller.
	
	; If you are not specifically trying to emulate the famicom behavior, consider this a fail.

	;; END OF TEST ;;
	LDA <RunningAllTests
	BNE TEST_ControllerClocking_SkipT2
	JSR WaitForVBlank
	LDA #0
	STA <dontSetPointer
	JSR PrintTextCentered
	.word $2370
	.byte "$4016 Double-Read like Famicom", $FF
	JSR ResetScroll
TEST_ControllerClocking_SkipT2:
	LDA #9 ; success code 2. (Famicom)
	RTS
;;;;;;;

FAIL_OAM_Corruption_RevE:
	JMP Stress2004_RevE

FAIL_OAM_Corruption:
	JMP TEST_Fail

OAMDATA_Check:
	LDA #$5A
	STA $2004 ; OAMADDR will be zero.
	TXA
	LDX #1
	STA $2002
	STA $2002, X ; safely write to $2003 without the risk of OAM corruption... a bit ironic considering the test we're running.
	LDA #$A5
	STA $2002
	LDA $2004
	CMP #$A5
	RTS
;;;;;;;

TEST_OAM_Corruption:
	; OAM Corruption is a bit complicated to understand, because OAM itself is a bit complicated when you get to a low enough level.
	; First things first, let's talk about how OAM is set up.
	; If you have been imagining OAM as an array of 256 bytes, and a secondary array of 32 bytes, we're going to need to change that.
	; There are 32 "rows", and each row has 9 bytes, which will will call "columns".
	; Here's how the columns are typically used (though as you will find in the "misaligned OAM Behavior" test, this is not always the case)
	; Column 0 is used as the Y position of an object.
	; Column 1 is used as the tile ID, used to look up what pattern the object will be drawn with.
	; Column 2 is used as the 5-bit attribute data, and is missing bits 2, 3, and 4.
	; Column 3 is used as the X position of an object.
	; Column 4 is used as the Y position of an object.
	; Column 5 is used as the tile ID, used to look up what pattern the object will be drawn with.
	; Column 6 is used as the 5-bit attribute data, and is missing bits 2, 3, and 4.
	; Column 7 is used as the X position of an object.
	; Column 8 is special, as it is used to store a single byte of secondary OAM. Misaligned OAM behavior will not change that.
	;
	; So each "row" contains 8 bytes of primary OAM, and 1 byte of secondary OAM.
	;
	; But it gets more complicated. 
	; If you've been imagining each read and write as, well, reading from an index of an array, or writing to an index of an array, we're going to need to change that.
	; Every bit of OAM is connected to a bitline. "Reading" will take the value from the bit of OAM and update the bitline's value. "Writing" will take the bitlines value and overwrite the bit of OAM.
	;
	; Let's take a look at a specific column.
	; Using column 0 as an example, we have 8 cells (used to represent an 8-bit value) except every cell is composed of two bits. (surprise!)
	; Each cell is stored as both the value of the bit, and its compliment!
	; So if the cell would be read as a 0, data is stored in this cell as '01', and if the cell would be read as 1, data is stored in this cell as '10'.
	; (With the first value of the pair being the bit, and the second value being the compliment.)
	;
	; When reading from OAM, both bits of each cell are read, and fed into an "SR latch", the output of which is fed into the OAM buffer. More on that later.
	;
	; So to recap, every bit is actually two bits, because its compliment is also stored along with it.
	; Every bit in every cell of every column is connected to a "bitline". (So every cell of every column has two bitlines.)
	; Every bitline is connected to every row.
	; So the bitline for cell 0 of column 0 is connected to all 32 rows.
	; The bitline for cell 0's compliment of column 0 is connected to all 32 rows.
	; Etc.
	;
	; In total there are 132 bitlines.
	; Column 0 has sixteen bitlines.
	; Column 1 has sixteen bitlines.
	; Column 2 has ten bitlines. (The attribute byte)
	; Column 3 has sixteen bitlines.
	; Column 4 has sixteen bitlines.
	; Column 5 has sixteen bitlines.
	; Column 6 has ten bitlines. (The attribute byte)
	; Column 7 has sixteen bitlines.
	; Column 8 has sixteen bitlines.
	;
	; And again, every bit line is connected to 32 cells.
	;
	; Now here's how OAM works.
	;
	; On every single PPU cycle, OAM is accessed. (regardless of if rendering is enabled or not, or if we're in VBlank. OAM is accessed on EVERY ppu cycle.)
	;
	; The contents of the bitlines when the PPU clock goes low will determine what happens.
	; When the clock goes low, a row and a column is selected. This will determine which byte of OAM we read from or write to.
	; If a pair of bitlines is '10' or '01' then the value will be written to the cell in the selected column of the selected row.
	; If a pair of bitlines is '11', then we read from the cell in the selected column of the selected row.
	; (We'll touch on how the bitline and its compliment are both set to 1 in a moment)
	; Keep in mind, when accessing a row of OAM, the entire row is accessed at once. Not just the selected column. Only the resulting bit lines for the selected column are read back afterwards though.
	;
	; When the PPU's clock goes high, OAM is "precharged".
	; This sets every single bit line to 1. including the compliments!
	; When precharge happens, none of the rows are selected, so nothing happens to OAM yet. Just the bit lines.
	; This how is reading from OAM works. Now that the bitline pair is '11', the cell that gets read will update the bitline with the value (and its compliment) that gets read.
	; Then the value that we read goes into a SR Latch.
	; There are up to 8 bits per column, so there are 8 SR latches.
	; Let's see how a pair of bitlines would update an SR latch.
	; The value of '10' would result in the SR latch outputting the value 1.
	; The value of '01' would result in the SR latch outputting the value 0.
	;
	; But what happens when reading from the attribute bytes? The attribute bytes of OAM are missing 3 pairs of bit lanes!
	; In that case, the bitlanes that aren't attached to anything are left unaffected, and remain as '11' after acessing OAM.
	; The value of '11' would result in the SR latch outputting the value 0. That's just how SR latches work: If both inputs are set, the output of the latch (and it's compliment) are both cleared.
	; The compliment of this SR latch isn't used though, so don't worry about it. Only the main output.
	;
	; Okay, so the timing of everything thus far is:
	; PPU Clock goes high, and the bitlines are all precharged to '11'.
	; PPU Clock goes low, (if a write is occuring, the bitlines are updated for the write to the appropriate column) and OAM is now accessed. Either read or written based on the value of the bitlines.
	; Then the resulting bitline-pairs for the accessed column are put into an SR latch, that will then populate the 8-bits of the OAM Buffer.
	;
	; And that's how reading and writing to OAM works. But it also sets up the stage for OAM corruption.
	;
	; OAM is accessed for the entire time the PPU clock is low.
	; But the OAM address (which determines what row and what column to access) can be changed at any moment.
	; During typical OAM Evaluation, the address is changed while the PPU clock is high. But other factors can change it while the PPU clock is low.
	; For instance, suppose you write to $2003. That changes the OAM Address!
	; What if rendering is suddenly enabled? That can change the OAM address as well, since the PPU always reads from primary OAM while rendering is disabled, but can read from secondary OAM (column 8) when rendering is enabled.
	; And since the OAM Address can be changed at any moment, this can lead to issues.
	;
	; Allow me to walk through an example.
	;
	; The PPU is currently in the middle of drawing a visible scanline, and rendering has been enabled since before VBlank ended.
	; Let's say we're looking at dot 10 of a scanline. At this moment, the PPU is getting ready to write to index 5 of secondary-OAM. That's column 8 of row 5.
	; Suppose at this moment, rendering is disabled, and doesn't re-enable until the middle of VBlank.
	; While rendering is disabled, the secondary OAM address does not change. The value of 5 persists.
	; The value of primary OAM doesn't change either while rendering is disabled! Well, unless you write to $2003.
	; For fun, let's do that. Let's write $80 to $2003 during VBlank.
	; While rendering is disabled (or blanked, because we're in VBlank) OAM is *still* being accessed on every PPU cycle.
	; So we read from row 16, column 0 every PPU cycle, and the value read there goes into the OAM Buffer.
	; But now let's skip ahead to the first "visible" dot. (Dot 1 of scanline 261. The pre-render line)
	; During this dot, something strage happens.
	; First things first, while the PPU clock is high, precharge all the bitlines of OAM in preparation to read when the clock goes low.
	; Though electricity travels pretty fast, it is not instantaneous.
	; The moment the PPU clock goes low, the OAM address is still pointing to row 16, column 0. (Because the signal stating that rendering is blanked is still high)
	; OAM is accessed at row 16. This affects every single bitline in every column. We're not writing during this cycle, so every bitline is read from their corresponding cells in this row.
	; But now the signal stating that rendering is blanked has gone low. This is dot 1 of the pre-render line after all, we're no longer in VBlank!
	; With that signal low, it turns out we're actually supposed to read from secondary OAM. (And then overwrite the value that we read with $FF before going into the OAM buffer)
	; The address has changed, and we are now accessing row 5 (becuase that's where the secondary OAM address was previously left).
	; But every single bitline has already been modified from when we accessed row 16 during this very same PPU cycle. They are no longer pre-charged.
	; So now every bit line WRITES to every cell of column 5. Oh no!
	; And that's OAM corruption.
	;
	; Basically, to make a long story short, the OAM address changes mid-access, and this results in the entire contents from the first row overwriting every cell in the newly accessed row.
	; And hopefully it makes sense why that happens. The value of `11` tells the OAM cells to read, updating the value to `10` or `01`, which tells the OAM cells to write that value down after switching rows.
	;
	;
	; Okay, okay. I get it. You probably aren't emulating your PPU with half-cycle precision, so can I just explain this in english please?
	; If you access two OAM addresses in the same cycle, then you actually write to a bunch of addresses during the second access. That's it.
	; Here is how this very specific controlled form of OAM corruption works.
	; We're going to disable rendering during a visible scanline, then enable rendering during VBlank. 
	; Then on the first visible PPU cycle after rendering enables, we're going to encounter an edge case in which 9 bytes of OAM are going to get overwritten.
	; The 9 bytes that get overwritten depend on the secondary OAM address, and the primary OAM address. Neither of which change on their own while rendering is disabled.
	; The 9 bytes of primary OAM address row overwrite the 9 bytes of the secondary OAM address row.
	;
	; Keep in mind, that's only how OAM corruption works in this case.
	; OAM corruption can also occur when writing to $2003, but since the timing of that is clock-alignment-specific, I won't be testing for that here.
	;
	; Okay, so what do you need to do to pass this test?
	; If you aren't emulating at a half-clock scale, then you are probably going to have to "fake it".
	; You can check if the OAM2 Address would point to a different row of OAM than the OAM1 Address on dot 1 of the pre-render line, or whenever you enable rendering.
	; And if so, just copy the 9 bytes from the primary OAM Address' row to the secondary OAM Address' row. But only if you are actually using the secondary OAM address on the dot in which rendering is enabled.
	; It's pretty convenient that dot 1 always uses the secondary OAM address.
	
	
	;;; Test 1 [OAM Corruption]: This emulator won't infinitely loop when running my sync test ;;;
	LDA <result_VblankSync_PreTest ;
	CMP #1                         ;
	BNE FAIL_OAM_Corruption        ;	
	JSR OAMDATA_Check              ; also verify that you can read from OAM. that's important.
	BEQ FAIL_OAM_Corruption_RevE   ; Revision E detected.
	CMP #$5A                       ;
	BNE FAIL_OAM_Corruption        ;
	INC <ErrorCode                 ; Okay, now that we know this emulator won't crash, that *actually* leads us to:
	
	;;; Test 2 [OAM Corruption]: Verify OAM corruption works. ;;;
	LDX #$00                       ; Row 0...
	LDY #$0F                       ; ...gets copied into row $0F. 
	JSR ControlledOAMCorruption    ; Corrupt row Y with row X.
	BNE FAIL_OAM_Corruption2       ; If OAM was not corrupted, fail the test.
	INC <ErrorCode                 ; Okay, now that we know this emulator won't crash, that *actually* leads us to:
	
	;;; Test 3 [OAM Corruption]: Verify OAM corruption with varying rows. ;;;
	                               ; Previously, we used OAM Corruption to copy row 0 into another row. Let's verify that OAM corruption can affect other rows!
	LDX #$01                       ;
	LDY #$1B                       ;
	JSR ControlledOAMCorruption    ; Corrupt row Y with row X.
	BNE FAIL_OAM_Corruption2       ;
	LDX #$17                       ;
	LDY #$02                       ;
	JSR ControlledOAMCorruption    ; Corrupt row Y with row X.
	BNE FAIL_OAM_Corruption2       ;
	LDX #$06                       ;
	LDY #$07                       ;
	JSR ControlledOAMCorruption    ; Corrupt row Y with row X.
	BNE FAIL_OAM_Corruption2       ;
	                               ;
	;; END OF TEST ;;              ;
	LDA #1                         ;
	RTS                            ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


FAIL_OAM_Corruption2:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

OAMCorruption_Setup:
	JSR ClearPage2                 ; Clear OAM.
	LDX #0                         ;
	LDY #$1F                         ;
OAMCorruption_OAMLoop:             ; write the row number into column 0 of every row of OAM.
	TYA                            ; 
	ASL A                          ; For example:
	ASL A                          ; 00 FF FF FF FF FF FF FF
	ASL A                          ; 01 FF FF FF FF FF FF FF
	TAX                            ; 02 FF FF FF FF FF FF FF
	TYA                            ; you get the idea.
	STA $200, X                    ;
	DEY                            ;
	BPL OAMCorruption_OAMLoop      ;
	RTS                            ;

ControlledOAMCorruption:                 ;
	STX <$22                             ; Source
	STY <$23                             ; Destination
	
	JSR OAMCorruption_Setup              ; Set up OAM for this test.
	
	JSR Sync_ToLine0Dot1                 ; Sync to dot 1
	                                     ;
	; Overhead
	JSR Clockslide_100                   ; Stall for a bit
	JSR Clockslide_100                   ;
	JSR Clockslide_15                    ;
	LDA <$23                             ;
	ASL A                                ;
	TAX                                  ;
	; End overhead
	                                     ;
ControlledOAMCorruption_Stall:           ;
	JSR Clockslide_100                   ;
	LDA <$00                             ;
	LDA <$00                             ; 9 cycles
	LDA <$00                             ;
	DEX                                  ;
	BPL ControlledOAMCorruption_Stall    ; 100 + 2 + 3 + 9 = 114
	                                     ;
	LDA #0                               ;
	STA $2001                            ; Disable rendering on dot (Y * 2 + 1)
	                                     ; In other words, disable rendering when the OAM2 address is Y.
	                                     ;
	                                     ; "But if rendering is disabled on dot 31, wouldn't that be *before* OAM2ADDR is incremented to $0F?"
	                                     ; You would think that, wouldn't you.
	                                     ; In short, there's an additional 1 ppu cycle delay *after* DBE goes low and the write to $2001 is finally latched by the ppu, before the "Rendering is disabled" signal is high.
	                                     ; This results in, despite rendering being disabled on dot 31, the OAM2ADDR is still incremented.
	                                     ;
	                                     ; Keep in mind that the CPU and PPU clocks are not guaranteed to be synced with each other, so "Disable rendering on dot (Y * 2 + 1)" has some sub-cycle tolerance.
	                                     ; You might disable rendering on dot 30 as the PPU clock is low, you might disable rendering on dot 32 while the clock is still high.
	                                     ; Regardless, this test is carefully timed such that the OAM2ADDR will be $0F, assuming you are emulating the delay properly.
	                                     ;
	JSR WaitForVBlank                    ; Wait for vblank
	LDA <$22                             ; A = X.
	; At this point, OAM1 address is zero.
	; Let's just skip this next step if X is zero.
	BEQ ControlledOAMCorruption_Skip2003
	ASL A                                ;
	ASL A                                ;
	ASL A                                ; Multiply by 8 to convert to row.
	STA $2002                            ; Store to PPU Read Buffer
	LDX #0                               ; X = 0.
	STA $2003, X                         ; Safely write to $2003 without running the risk of further OAM corruption.
ControlledOAMCorruption_Skip2003:        ;
	LDA #$1E                             ;
	STA $2001                            ; Now that it's vblank, let's enable rendering.
	                                     ;
	JSR Clockslide_29780                 ; Stall for a whole frame. (OAM Corruption happens during this)
	                                     ;
	LDA #$0                              ; 
	STA $2001                            ; Disable rendering again so we can read from OAM without issue.
	JSR CopyOAMToPage5                   ; Read from OAM without issue.
	                                     ;
	LDX #0                               ;
	LDY #0                               ;
ControlledOAMCorruption_Transfer         ;
	LDA $500, Y                          ;
	STA $50, X                           ;
	INX                                  ;
	INY                                  ; Y += 8.
	INY                                  ; Yeah, I could probably optimize this, but it's easier to read this way.
	INY                                  ;
	INY                                  ;
	INY                                  ;
	INY                                  ;
	INY                                  ;
	INY                                  ;
	BNE ControlledOAMCorruption_Transfer ;
	                                     ;
	LDX <$23                             ; X = the source row.
	LDA <$50, X                          ; load A.
	LDX <$22                             ; X = the destination row.
	CMP <$50, X                          ; Compare with the value in the destination row.
	RTS                                  ; And RTS so the branch to FAIL doesn't need to do any stack stuff.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

CopyLowestPageBytesTo60:
	LDA $7FF
	STA $400
	LDA $7FE
	STA $300

	LDA <$00
	STA <$60
	LDA $100
	STA <$61
	LDA $200
	STA <$62
	LDA $300
	STA <$63
	LDA $400
	STA <$64
	LDA $500
	STA <$65
	LDA $600
	STA <$66
	LDA $700
	STA <$67
	LDA #$11
	STA <$68
	RTS
;;;;;;;

WriteFFToLowestPageBytes:
	LDA $400
	STA $7FF
	LDA $300
	STA $7FE

	LDA #$FF
	STA <$00
	STA $100
	STA $200
	STA $300
	STA $400
	STA $500
	STA $600
	STA $700
	RTS
;;;;;;;

JSREdgeCases_160:
	TSX
	TXA
	LDX #$68
	TXS
	TAX
	JSR $0650 ; This will actually JSR to address $0150. That's because the high byte is overwritten by the JSR instruction as it is being executed.
	TXS
	RTS
;;;;;;;

FAIL_JSREdgeCases:
	JMP TEST_Fail

TEST_JSREdgeCases:
	;;; Test 1 [JSR Edge Cases]: Does JSR push the correct values to the stack for the return address? ;;;
	; This test is actually ran briefly after power on, since the results are used in "CopyReturnAddressToByte0" and "FixRTS"
	; If the opcode is at address $1234, the return address pushed to the stack is $1236.
	; An RTS instruction would then return to $1236, and increment the PC to $1237.
	LDA <rtsOff           ; First things first, if this isn't zero fail the test.
	BNE FAIL_JSREdgeCases
	INC <ErrorCode

	;;; Test 2 [JSR Edge Cases]: Is the high byte operand read AFTER the data is pushed to the stack? ;;;

	; Here are all the cycles of JSR. (Simplified. JSR is actually a super odd instruction. I recommend looking at it in visual 6502 some time.)
	; 1: Read the opcode.
	; 2: Read the first operand.
	; 3: Dummy read from stack.
	; 4: Push PC High to the stack.
	; 5: Push PC Low to the stack.
	; 6: Read the second operand, and update the program counter.

	; To test this, I'll write a JSR to address $0650, but the test will run from address $0160.
	; However, the stack pointer will be at $162, overwriting it with 01 before the high byte operand is read.
	
	; Address $166: 20 50 06
	
	; Despite appearing to be a JSR to $0650, this jumps to $0150 instead.
	; This code also avoids crashes with the alternate incorrect answer, where you incorrectly JSR to $0168 (if both writes to the stack incorrectly occur before reading either operand.)
	
	; Let's set up some code at those locations.
	LDA #$C8 ; INY
	STA $150
	LDA #$60
	STA $151
	STA $650

	LDX #$A
TEST_JSREdgeCases_Loop:
	LDA JSREdgeCases_160, X
	STA $160, X
	DEX
	BPL TEST_JSREdgeCases_Loop
	LDY #0
	JSR $160 ; run the test here.
	CPY #1
	BNE FAIL_JSREdgeCases
	INC <ErrorCode

	;;; Test 3 [JSR Edge Cases]: Open bus pre-requisite ;;;
	LDA $4000
	CMP #$40
	BNE FAIL_JSREdgeCases
	LDA #$5A
	STA $2002
	LDX #$10
	LDA $3FF0, X
	CMP #$5A
	BNE FAIL_JSREdgeCases
	INC <ErrorCode

	;;; Test 4 [JSR Edge Cases]: What value is on the data bus after JSR? ;;;
	
	; This test will do the following at address $005E. JSR $4000
	; If pass, it will run RTI.
	; If fail, it will likely run RTS. (But no guarantee, since who knows how inaccurate emulation will run)	
	
	; RTI will pull off 3 bytes, [flags] [pcl] [pch]. 
	; therefore, I should push the desired high byte to the stack before the JSR.
	
	LDA #$60
	STA $0505
	LDA #$68
	STA $600
	LDA #$A9
	STA $601
	LDA #$FF
	STA $602
	LDA #$48
	STA $603
	LDA #$40
	STA $604
	
	LDX #0
TEST_JSREdgeCases_RAMCodeLoop:
	LDA TEST_JSREdgeCases_RAMCode, X
	STA $55B,X
	INX
	CPX #10
	BNE TEST_JSREdgeCases_RAMCodeLoop
	LDX #0
	JSR $055B ; run the code copied from TEST_JSREdgeCases_RAMCode
	CPX #1
	BEQ FAIL_JSREdgeCases

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;
	
TEST_JSREdgeCases_RAMCode: ; The following code gets copied to RAM.
	LDA #$05
	PHA
	JSR $4000
	PLA
	LDX #1
	RTS
;;;;;;;

TEST_AllNops_Evaluate:	; This just checks a bunch of variables to make sure the NOP instruction didn't modify any of them.
	LDA <$52 ; Read the copy of the flags
	CMP <$51 ; and compare with the expected results.
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_Flags
	LDA <$CA
	STA <$50
	CMP #$5A
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_Memory
	LDA <Copy_A
	CMP #$40
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_A
	CPX #$40
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_X
	CPY #$40
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_Y
	TSX
	INX
	INX
	INX
	INX
	CPX <Copy_SP
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_SP
	INC <ErrorCode
	LDX #$40
	RTS
;;;;;;;

TEST_AllNops_EvaluateAbsolute: ; This does the same thing as TEST_AllNops_Evaluate, but it checks a different address and confirms PPU VBlank flag was modified.
	LDA <$52 ; Read the copy of the flags
	CMP <$51 ; and compare with the expected results.
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_Flags
	LDA $02EA
	STA <$50
	CMP #$5A
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_Memory
	LDA <Copy_A
	CMP #$40
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_A
	CPX #$40
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_X
	CPY #$40
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_Y
	TSX
	INX
	INX
	INX
	INX
	CPX <Copy_SP
	.byte $F0, $03 ; BEQ +3 bytes
	JMP TEST_AllNops_Evaluate_SP
	LDA $2002
	.byte $10, $03 ; BPL +3 bytes
	JMP TEST_AllNops_Evaluate_Dummy
	INC <ErrorCode
	LDA #$40
	TAX
	RTS
;;;;;;;

SetPointerAndWaitForVBlank:
	LDA #0
	STA <dontSetPointer						; make sure the PrintTextCentered uses 2 bytes to the value of the v register.
	JSR WaitForVBlank						; Wait for VBlank so we're not updating the nametable out of VBlank.
	RTS
;;;;;;;

TEST_AllNops_Evaluate_Flags: 				; If this is executed, NOP updated the CPU status flags.
	LDA <RunningAllTests
	BNE TEST_AllNops_Evaluate_Flags_Skip 	; Skip drawing to the screen if this is running for the all-test-menu.
	JSR SetPointerAndWaitForVBlank
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2370
	.byte "NOP modified flags.", $FF
	JSR ResetScroll							; Reset scroll so the next frame doesn't look wrong.
TEST_AllNops_Evaluate_Flags_Skip:
	JMP TEST_AllNops_Evaluate_Fail			; and fail the test, removing two bytes from the stack, then getting the proper error code.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_AllNops_Evaluate_Memory: 				; If this is executed, NOP updated a value in RAM.
	LDA <RunningAllTests
	BNE TEST_AllNops_Evaluate_Mem_Skip 		; Skip drawing to the screen if this is running for the all-test-menu.
	JSR SetPointerAndWaitForVBlank
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2370
	.byte "NOP wrote to RAM.", $FF
	JSR ResetScroll							; Reset scroll so the next frame doesn't look wrong.
TEST_AllNops_Evaluate_Mem_Skip:
	JMP TEST_AllNops_Evaluate_Fail			; and fail the test, removing two bytes from the stack, then getting the proper error code.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_AllNops_Evaluate_A: 					; If this is executed, NOP updated the A register.
	LDA <RunningAllTests
	BNE TEST_AllNops_Evaluate_A_Skip 		; Skip drawing to the screen if this is running for the all-test-menu.
	JSR SetPointerAndWaitForVBlank
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2370
	.byte "NOP updated A.", $FF
	JSR ResetScroll							; Reset scroll so the next frame doesn't look wrong.
TEST_AllNops_Evaluate_A_Skip:
	JMP TEST_AllNops_Evaluate_Fail			; and fail the test, removing two bytes from the stack, then getting the proper error code.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_AllNops_Evaluate_X: 					; If this is executed, NOP updated the X register.
	LDA <RunningAllTests
	BNE TEST_AllNops_Evaluate_X_Skip 		; Skip drawing to the screen if this is running for the all-test-menu.
	JSR SetPointerAndWaitForVBlank
	CPX #$3F
	BEQ TEST_AllNops_Evaluate_WrongOperands ; If X == FF, this instruction had the wrong number of operands.
	CPX #$3E
	BEQ TEST_AllNops_Evaluate_WrongOperands ; If X == FE, this instruction had the wrong number of operands.
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2370
	.byte "NOP updated X.", $FF
	JSR ResetScroll							; Reset scroll so the next frame doesn't look wrong.
TEST_AllNops_Evaluate_X_Skip:
	JMP TEST_AllNops_Evaluate_Fail			; and fail the test, removing two bytes from the stack, then getting the proper error code.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_AllNops_Evaluate_WrongOperands: 		; If this is executed, NOP had the wrong number of operands.
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2370
	.byte "NOP was wrong size.", $FF 		; This NOP did not have the correct amount of operand bytes
	JSR ResetScroll							; Reset scroll so the next frame doesn't look wrong.
	JMP TEST_AllNops_Evaluate_Fail			; and fail the test, removing two bytes from the stack, then getting the proper error code.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_AllNops_Evaluate_Y: 					; If this is executed, NOP updated the Y register.
	LDA <RunningAllTests
	BNE TEST_AllNops_Evaluate_Y_Skip 		; Skip drawing to the screen if this is running for the all-test-menu.
	JSR SetPointerAndWaitForVBlank
	CPY #$41
	BEQ TEST_AllNops_Evaluate_WrongOperands	; If Y == 1, this instruction had the wrong number of operands.
	CPY #$42
	BEQ TEST_AllNops_Evaluate_WrongOperands	; If Y == 2, this instruction had the wrong number of operands.
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2370
	.byte "NOP updated Y.", $FF
	JSR ResetScroll							; Reset scroll so the next frame doesn't look wrong.
TEST_AllNops_Evaluate_Y_Skip:
	JMP TEST_AllNops_Evaluate_Fail			; and fail the test, removing two bytes from the stack, then getting the proper error code.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_AllNops_Evaluate_SP: 					; If this is executed, NOP updated the Stack Pointer.
	LDA <RunningAllTests
	BNE TEST_AllNops_Evaluate_SP_Skip
	JSR SetPointerAndWaitForVBlank
	JSR WaitForVBlank						; Wait for VBlank so we're not updating the nametable out of VBlank.
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2370
	.byte "NOP updated Stack P.", $FF
	JSR ResetScroll							; Reset scroll so the next frame doesn't look wrong.
TEST_AllNops_Evaluate_SP_Skip:
	LDX <Copy_SP
	DEX
	DEX
	TXS
	JMP TEST_AllNops_Evaluate_Fail			; and fail the test, removing two bytes from the stack, then getting the proper error code.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_AllNops_Evaluate_Dummy: 				; If this is executed, NOP did not dummy read $2002.
	LDA <RunningAllTests
	BNE TEST_AllNops_Evaluate_Dum_Skip
	JSR SetPointerAndWaitForVBlank
	JSR WaitForVBlank						; Wait for VBlank so we're not updating the nametable out of VBlank.
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2370
	.byte "NOP must dummy read.", $FF
	JSR ResetScroll							; Reset scroll so the next frame doesn't look wrong.
TEST_AllNops_Evaluate_Dum_Skip:
	JMP TEST_AllNops_Evaluate_Fail			; and fail the test, removing two bytes from the stack, then getting the proper error code.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

TEST_AllNops_FixFlags:
	LDA <$51
	PHA
	PLP
	LDA #$40
	RTS
;;;;;;;

TEST_AllNops_StoreFlags:
	STA <Copy_A
	PHP
	PLA
	STA <$52
	RTS
;;;;;;;

TEST_AllNops_Evaluate_Fail
	PLA
	PLA
	PLA
	PLA
	JMP TEST_Fail	
;;;;;;;;;;;;;;;;;

TEST_AllNops_StoreFlagsAndEvaluate:
	JSR TEST_AllNops_StoreFlags ; Store flags to be read during evaluation.
	JSR TEST_AllNops_Evaluate
	RTS
;;;;;;;

TEST_AllNops_StoreFlagsAndAbsEvaluate:
	JSR TEST_AllNops_StoreFlags ; Store flags to be read during evaluation.
	JSR TEST_AllNops_EvaluateAbsolute
	RTS
;;;;;;;

TEST_AllNOPs:
	; run some thorough tests on all unofficial NOP instructions.
	; This test will verify that:
	; NOP instructions have the correct number of operands.
	; NOP does not update the CPU Status flags.
	; NOP does not update the value in memory at the target address.
	; NOP does not update the A register.
	; NOP does not update the X register.
	; NOP does not update the Y register.
	; NOP does not update the Stack Pointer.
	; NOP does perform a dummy read, which can update the PPU VBlank Flag.	
	
	LDA #$5A ; Magic number to be compared with after each test.
	STA <$CA ; #$5A at address $CA
	STA $02EA; #$5A at address $02EA
	TSX
	STX <Copy_SP ; Make a copy of the stack pointer to be checked after each NOP as well.
	; Though I can't imagine anybody would unknowingly make a NOP instruction update the stack pointer, ha!
	
	LDA #$40 ; Set A, X, and Y to zero
	TAX
	TAY
	
	PHP ; And store a copy of the status flags at address $51
	PLA
	STA <$51 ; flags at address $51
	
	LDA #$40	; Initialize A to zero for the test.
	
	;;; Test 1 [All NOP Instructions]: opcode $04 ;;;
	LDY #$41
	LDA #$40
	.byte $04, $CA ; NOP <$CA
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test 2 [All NOP Instructions]: opcode $0C ;;;
	JSR WaitForVBlank	; This test checks if NOP $2002 will update the PPU VBlank Flag.
	JSR Clockslide_29780; So we need to wait an additional frame.
	JSR TEST_AllNops_FixFlags ; Fix flags that were changed by WaitForVBlank and Clockslide_29780.
	.byte $0C, $EA, $3A ; NOP $3ACA (A mirror of $2002)
	.byte $0C, $EA, $1A ; NOP $1ACA (A mirror of $02CA)
	.byte $0C, $CA, $CA ; NOP $CACA (This is to verify the correct number of operands. $CA is the DEX instruction.)
	JSR TEST_AllNops_StoreFlagsAndAbsEvaluate
	
	;;; Test 3 [All NOP Instructions]: opcode $14 ;;;
	LDY #$41
	LDA #$40
	.byte $14, $CA ; NOP <$CA, X
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test 4 [All NOP Instructions]: opcode $1A ;;;
	LDY #$42
	LDA #$40
	.byte $1A ; NOP (implied)
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test 5 [All NOP Instructions]: opcode $1C ;;;
	JSR WaitForVBlank	; This test checks if NOP $2002 will update the PPU VBlank Flag.
	JSR Clockslide_29780; So we need to wait an additional frame.
	JSR TEST_AllNops_FixFlags ; Fix flags that were changed by WaitForVBlank and Clockslide_29780.
	.byte $1C, $EA, $3A ; NOP $3ACA, X (A mirror of $2002)
	.byte $1C, $EA, $1A ; NOP $1ACA, X (A mirror of $02CA)
	.byte $1C, $CA, $CA ; NOP $CACA, X (This is to verify the correct number of operands. $CA is the DEX instruction.)
	JSR TEST_AllNops_StoreFlagsAndAbsEvaluate
	
	;;; Test 6 [All NOP Instructions]: opcode $34 ;;;
	LDY #$41
	LDA #$40
	.byte $34, $CA ; NOP <$CA, X
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test 7 [All NOP Instructions]: opcode $3A ;;;
	LDY #$42
	LDA #$40
	.byte $3A ; NOP (implied)
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test 8 [All NOP Instructions]: opcode $3C ;;;
	JSR WaitForVBlank	; This test checks if NOP $2002 will update the PPU VBlank Flag.
	JSR Clockslide_29780; So we need to wait an additional frame.
	JSR TEST_AllNops_FixFlags ; Fix flags that were changed by WaitForVBlank and Clockslide_29780.
	.byte $3C, $EA, $3A ; NOP $3ACA, X (A mirror of $2002)
	.byte $3C, $EA, $1A ; NOP $1ACA, X (A mirror of $02CA)
	.byte $3C, $CA, $CA ; NOP $CACA, X (This is to verify the correct number of operands. $CA is the DEX instruction.)
	JSR TEST_AllNops_StoreFlagsAndAbsEvaluate
	
	;;; Test 9 [All NOP Instructions]: opcode $44 ;;;
	LDY #$41
	LDA #$40
	.byte $44, $CA ; NOP <$CA
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate

	;;; Test A [All NOP Instructions]: opcode $54 ;;;
	LDY #$41
	LDA #$40
	.byte $54, $CA ; NOP <$CA, X
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test B [All NOP Instructions]: opcode $5A ;;;
	LDY #$42
	LDA #$40
	.byte $5A ; NOP (implied)
	JSR TEST_AllNops_StoreFlags ; Store flags to be read during evaluation.
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate+3
	
	;;; Test C [All NOP Instructions]: opcode $5C ;;;
	JSR WaitForVBlank	; This test checks if NOP $2002 will update the PPU VBlank Flag.
	JSR Clockslide_29780; So we need to wait an additional frame.
	JSR TEST_AllNops_FixFlags ; Fix flags that were changed by WaitForVBlank and Clockslide_29780.
	.byte $5C, $EA, $3A ; NOP $3ACA, X (A mirror of $2002)
	.byte $5C, $EA, $1A ; NOP $1ACA, X (A mirror of $02CA)
	.byte $5C, $CA, $CA ; NOP $CACA, X (This is to verify the correct number of operands. $CA is the DEX instruction.)
	JSR TEST_AllNops_StoreFlagsAndAbsEvaluate
	
	;;; Test D [All NOP Instructions]: opcode $64 ;;;
	LDY #$41
	LDA #$40
	.byte $64, $CA ; NOP <$CA
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test E [All NOP Instructions]: opcode $74 ;;;
	LDY #$41
	LDA #$40
	.byte $74, $CA ; NOP <$CA, X
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test F [All NOP Instructions]: opcode $7A ;;;
	LDY #$42
	LDA #$40
	.byte $7A ; NOP (implied)
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test G [All NOP Instructions]: opcode $7C ;;;
	JSR WaitForVBlank	; This test checks if NOP $2002 will update the PPU VBlank Flag.
	JSR Clockslide_29780; So we need to wait an additional frame.
	JSR TEST_AllNops_FixFlags ; Fix flags that were changed by WaitForVBlank and Clockslide_29780.
	.byte $7C, $EA, $3A ; NOP $3ACA, X (A mirror of $2002)
	.byte $7C, $EA, $1A ; NOP $1ACA, X (A mirror of $02CA)
	.byte $7C, $CA, $CA ; NOP $CACA, X (This is to verify the correct number of operands. $CA is the DEX instruction.)
	JSR TEST_AllNops_StoreFlagsAndAbsEvaluate
	
	;;; Test H [All NOP Instructions]: opcode $80 ;;;
	LDY #$41
	LDA #$40
	.byte $80, $CA ; NOP #CA
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test I [All NOP Instructions]: opcode $82 ;;;
	LDY #$41
	LDA #$40
	.byte $82, $CA ; NOP #CA
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test J [All NOP Instructions]: opcode $89 ;;;
	LDY #$41
	LDA #$40
	.byte $89, $CA ; NOP #CA
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test K [All NOP Instructions]: opcode $C2 ;;;
	LDY #$41
	LDA #$40
	.byte $C2, $CA ; NOP #CA
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test L [All NOP Instructions]: opcode $D4 ;;;
	LDY #$41
	LDA #$40
	.byte $D4, $CA ; NOP <$CA, X
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test M [All NOP Instructions]: opcode $DA ;;;
	LDY #$42
	LDA #$40
	.byte $DA ; NOP (implied)
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test N [All NOP Instructions]: opcode $DC ;;;
	JSR WaitForVBlank	; This test checks if NOP $2002 will update the PPU VBlank Flag.
	JSR Clockslide_29780; So we need to wait an additional frame.
	JSR TEST_AllNops_FixFlags ; Fix flags that were changed by WaitForVBlank and Clockslide_29780.
	.byte $DC, $EA, $3A ; NOP $3ACA, X (A mirror of $2002)
	.byte $DC, $EA, $1A ; NOP $1ACA, X (A mirror of $02CA)
	.byte $DC, $CA, $CA ; NOP $CACA, X (This is to verify the correct number of operands. $CA is the DEX instruction.)
	JSR TEST_AllNops_StoreFlagsAndAbsEvaluate
	
	;;; Test O [All NOP Instructions]: opcode $E2 ;;;
	LDY #$41
	LDA #$40
	.byte $E2, $CA ; NOP #CA
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test P [All NOP Instructions]: opcode $EA ;;;
	LDY #$42
	LDA #$40
	.byte $EA ; NOP (implied)
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test Q [All NOP Instructions]: opcode $F4 ;;;
	LDY #$41
	LDA #$40
	.byte $F4, $CA ; NOP <$CA, X
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test R [All NOP Instructions]: opcode $FA ;;;
	LDY #$42
	LDA #$40
	.byte $FA ; NOP (implied)
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	DEY	; With the wrong number of operands, X is decremented, and Y will be non-zero.
	JSR TEST_AllNops_StoreFlagsAndEvaluate
	
	;;; Test S [All NOP Instructions]: opcode $FC ;;;
	JSR WaitForVBlank	; This test checks if NOP $2002 will update the PPU VBlank Flag.
	JSR Clockslide_29780; So we need to wait an additional frame.
	JSR TEST_AllNops_FixFlags ; Fix flags that were changed by WaitForVBlank and Clockslide_29780.
	.byte $FC, $EA, $3A ; NOP $3ACA, X (A mirror of $2002)
	.byte $FC, $EA, $1A ; NOP $1ACA, X (A mirror of $02CA)
	.byte $FC, $CA, $CA ; NOP $CACA, X (This is to verify the correct number of operands. $CA is the DEX instruction.)
	JSR TEST_AllNops_StoreFlagsAndAbsEvaluate
	
	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

FAIL_PaletteRAMQuirks_RevE:
	JMP Stress2004_RevE ; I think the message from this one is better, and it marks the test to be skipped instead of "pass, E"

FAIL_PaletteRAMQuirks:
	JSR WaitForVBlank
	JSR SetUpDefaultPalette
	JSR ResetScroll
	JSR EnableRendering
	JMP TEST_Fail

TEST_PaletteRAMQuirks:
	;;; Test 1 [Palette RAM Quirks]: Does this emulator pass the PPU Read Buffer Test? ;;;
	; As a pre-requisite, this test requires you pass TEST_PPUReadBuffer
	JSR TEST_PPUReadBuffer
	LDX #1
	STX <ErrorCode ; Set the error code to 1.
	CMP #$39 ; Revision E or earlier behavior.
	BEQ FAIL_PaletteRAMQuirks_RevE
	CMP #$41 ; Revision G or later behavior.
	BNE FAIL_PaletteRAMQuirks
	INC <ErrorCode
	
	;;; Test 2 [Palette RAM Quirks]: Palette RAM should be mirrored through $3FFF ;;;
	JSR DisableRendering
	JSR SetPPUADDRFromWord
	.byte $3F, $0F
	LDA #$3F
	STA $2007
	JSR SetPPUADDRFromWord
	.byte $3F, $EF
	LDA #0
	STA $2002 ; clear the PPU bus
	LDA $2007
	CMP #$3F
	BNE FAIL_PaletteRAMQuirks
	
	INC <ErrorCode
	;;; Test 3 [Palette RAM Quirks]: The backdrop colors for palettes 1, 2, and 3 are not mirrors of the backdrop color of palette 0 ;;;
	JSR WaitForVBlank
	JSR SetPPUADDRFromWord
	.byte $3F, $00
	LDA #$3F
	STA $2007
	LDA $2007 ; $3F01
	LDA $2007 ; $3F02
	LDA $2007 ; $3F03
	LDA #0
	STA $2002 ; clear the PPU bus
	LDA $2007 ; $3F04
	CMP #$3F
	BEQ FAIL_PaletteRAMQuirks
	LDA $2007 ; $3F05
	LDA $2007 ; $3F06
	LDA $2007 ; $3F07
	LDA #0
	STA $2002 ; clear the PPU bus
	LDA $2007 ; $3F08
	CMP #$3F
	BEQ FAIL_PaletteRAMQuirks
	LDA $2007 ; $3F09
	LDA $2007 ; $3F0A
	LDA $2007 ; $3F0B
	LDA #0
	STA $2002 ; clear the PPU bus
	LDA $2007 ; $3F0C
	CMP #$3F
	BEQ FAIL_PaletteRAMQuirks2
	JSR SetUpDefaultPalette
	INC <ErrorCode
	
	;;; Test 4 [Palette RAM Quirks]: The backdrop colors for sprites are mirrors of the backdrop colors for backgrounds ;;;
	JSR WaitForVBlank ; These functions (at the cost of taking up as few bytes here as possible) take a long time to run.
	JSR SetPPUADDRFromWord ; I'd like to avoid drawing garbage colors on screen during these tests, so we're waiting for VBlank.
	.byte $3F, $00
	LDA #$3F
	STA $2007
	JSR SetPPUADDRFromWord ; And let's read from the mirror of this palette RAM address.
	.byte $3F, $10
	LDA #0
	STA $2002 ; clear the PPU bus
	LDA $2007
	CMP #$3F			   ; We wrote $3F, so the mirror here should read $3F.
	BNE FAIL_PaletteRAMQuirks2
	JSR SetUpDefaultPalette
	JSR WaitForVBlank
	
	JSR WaitForVBlank ; These functions (at the cost of taking up as few bytes here as possible) take a long time to run.
	JSR SetPPUADDRFromWord ; I'd like to avoid drawing garbage colors on screen during these tests, so we're waiting for VBlank.
	.byte $3F, $14
	LDA #$3F
	STA $2007
	JSR SetPPUADDRFromWord ; And let's read from the mirror of this palette RAM address.
	.byte $3F, $04
	LDA #0
	STA $2002 ; clear the PPU bus
	LDA $2007
	CMP #$3F			   ; We wrote $3F, so the mirror here should read $3F.
	BNE FAIL_PaletteRAMQuirks2
	JSR SetUpDefaultPalette
	JSR WaitForVBlank

	JSR WaitForVBlank ; These functions (at the cost of taking up as few bytes here as possible) take a long time to run.
	JSR SetPPUADDRFromWord ; I'd like to avoid drawing garbage colors on screen during these tests, so we're waiting for VBlank.
	.byte $3F, $08
	LDA #$3F
	STA $2007
	JSR SetPPUADDRFromWord ; And let's read from the mirror of this palette RAM address.
	.byte $3F, $18
	LDA #0
	STA $2002 ; clear the PPU bus
	LDA $2007
	CMP #$3F			   ; We wrote $3F, so the mirror here should read $3F.
	BNE FAIL_PaletteRAMQuirks2
	JSR SetUpDefaultPalette
	JSR WaitForVBlank
	
	JMP TEST_PaletteRAMQuirksCont
FAIL_PaletteRAMQuirks2:
	JMP FAIL_PaletteRAMQuirks
TEST_PaletteRAMQuirksCont:
	
	JSR WaitForVBlank ; These functions (at the cost of taking up as few bytes here as possible) take a long time to run.
	JSR SetPPUADDRFromWord ; I'd like to avoid drawing garbage colors on screen during these tests, so we're waiting for VBlank.
	.byte $3F, $1C
	LDA #$3F
	STA $2007
	JSR SetPPUADDRFromWord ; And let's read from the mirror of this palette RAM address.
	.byte $3F, $0C
	LDA #0
	STA $2002 ; clear the PPU bus
	LDA $2007
	CMP #$3F			   ; We wrote $3F, so the mirror here should read $3F.
	BNE FAIL_PaletteRAMQuirks2
	JSR SetUpDefaultPalette

	INC <ErrorCode
	;;; Test 5 [Palette RAM Quirks]: The values in Palette RAM are 6 bit, not 8 bit. ;;;
	JSR WaitForVBlank
	JSR SetPPUADDRFromWord
	.byte $3F, $1F
	LDA #$FF
	STA $2007
	JSR SetPPUADDRFromWord
	.byte $3F, $1F
	LDA #0
	STA $2002 ; clear the PPU bus
	LDA $2007
	CMP #$3F
	BNE FAIL_PaletteRAMQuirks2
	
	JSR SetPPUADDRFromWord
	.byte $3F, $1F
	LDA #$FF
	STA $2007
	JSR SetPPUADDRFromWord
	.byte $3F, $1F
	LDA #$FF
	STA $2002 ; Set the ppu bus to $FF
	LDA $2007 ; The upper 2 bits read from palette RAM are copies of the PPU bus.
	CMP #$FF
	BNE FAIL_PaletteRAMQuirks2
	INC <ErrorCode

	;;; Test 6 [Palette RAM Quirks]: Reading from Palette RAM with greyscale mode enabled always reads the lower four bits as zero ;;;
	
	JSR SetPPUADDRFromWord
	.byte $3F, $1C
	LDA #$5A
	STA $2007 ; write $5A to palette RAM
	JSR SetPPUADDRFromWord
	.byte $3F, $1C
	LDA #1
	STA $2001 ; Enable greyscale
	LDA $2007 ; Read $10 from palette ram! (notably, not $5A, which is the value we wrote. Not even $1A. Rather, the lower four bits are all zero.)
	CMP #$10
	BNE FAIL_PaletteRAMQuirks2
	INC <ErrorCode

	;;; Test 7 [Palette RAM Quirks]: Writing to Palette RAM with greyscale mode enabled does not affect the lower four bits ;;;
	LDA #$16
	STA $2007
	JSR DisableRendering ; clears $2001, bit 0
	JSR SetPPUADDRFromWord
	.byte $3F, $1D
	LDA $2007
	CMP #$16
	BNE FAIL_PaletteRAMQuirks3

	;; END OF TEST ;;
	JSR SetUpDefaultPalette
	JSR ResetScroll
	JSR EnableRendering
	LDA #1
	RTS
;;;;;;;

FAIL_PaletteRAMQuirks3:
	JMP FAIL_PaletteRAMQuirks

FAIL_INC4014:
	JMP TEST_Fail

TEST_INC4014:
	;;; Test 1 [INC $4014]: This test relies on the DMC DMA updating the data bus ;;;
	
	LDA <result_DMCDMASync_PreTest	; This is written before the main menu loads when resetting the ROM. If you aren't passing this test (and using save states), you'll need to reboot the ROM to update this value.
	CMP #1
TEST_INC4014_BNEFAIL: ; I ran out of bytes to branch from the bottom of this test to FAIL_INC4014, but since that branch is also a BNE, I'll just branch here if that one fails.
	BNE FAIL_INC4014 ; Fail if the DMC DMA doesn't update the data bus.
	INC <ErrorCode

	;;; Test 2 [INC $4014]: The OAM DMA uses the second value written from the INC as the page number ;;;
		
	JSR DisableRendering
	
	; Put a tile on screen (in the overscan area) for sprite zero to collide with.
	JSR PrintCHR
	.word $200F
	.byte $FE, $FF	
	JSR ResetScroll

	; Objective: INC $4014, where the data bus has the value 05. Then it can be INC'd to 06.
	; So we're going to run INC $4014, and use a precisely timed DMC DMA to set the data bus to 5.
	; Also since it'd be nice for this to work on all revisions, I'm using a sprite zero hit instead of reading from $2004
	; prep page 6 with OAM data to trigger a sprite zero hit.
	LDA #$10
	STA $601
	LDA #$78
	STA $603	
	
	JSR DMASyncWith05
	; 50 CPU cycles until the DMA
	JSR Clockslide_46
	INC $4014 
	; [read opcode (EE)]
	; [read operand: low byte (14)]
	; [read operand: high byte (15)]
	; [DMC DMA (05)]
	; [read from $4014 (05)]
	; [write (05) to $4014. Increment (05) to (06)]
	; [write (06) to $4014]
	
	; Since DMAs cannot start on a CPU write cycle, it gets delayed until after the second write. Therefore the OAM DMA happens only once, using page 06.	
	; I don't think OAM decay will affect this, but we're going to stall until VBlank, and then until the next vblank. Then check $2002 before VBlank ends.
	
	JSR WaitForVBlank
	JSR EnableRendering
	JSR WaitForVBlank
	
	JSR DisableRendering
	
	; clear that byte we added on the nametable for the sprite zero hit.
	JSR PrintCHR
	.word $200F
	.byte $24, $FF	
	JSR ResetScroll
	
	LDA $2002 ; read PPUSTATUS
	AND #$40 ; filter for the Sprite Zero hit info.
	BEQ FAIL_INC4014
	INC ErrorCode
	
	;;; Test 3 [INC $4014]: Only a single OAM DMA occurs ;;;
	JSR DisableRendering
	LDA #$E6
	STA $700
	LDA #$50
	STA $701 ; INC <$50
	LDA #$40
	STA $702 ; RTI
	
	LDA #0
	JSR VblSync_Plus_A
		
	INC $4014 ; This takes approximately 519 CPU cycles.
	
	LDA $2002 ; Prevent the NMI from running inside the Enable NMI subroutine.
	JSR EnableNMI
	LDA #0
	STA <$50 ; clear this value. (the NMI could have happened inside the Enable NMI routine with improper emulation)
	; So the NMI is in about 29261 CPU cycles. (if the test passed)
	; If it failed, the NMI is in about 28747 cycles.
	
	JSR ClockslideFromWord
	.word 28800
	JSR DisableNMI ; If it failed, the NMI has already occurred.
	LDA <$50
	BNE TEST_INC4014_BNEFAIL	
	;; END OF TEST ;;

	LDA #1
	RTS
;;;;;;;

FAIL_tRegisterQuirks:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_tRegisterQuirks:
	;;; Test 1 [t Register Quirks]: Verify the scroll is working when writing to $2006 first. ;;;
	JSR DisableRendering
	JSR ClearNametable2_With24 ; Nametable 2 is polluted from other tests. Since it gets drawn during this test, let's clear it first.
	JSR PrintCHR
	.word $2D84
	.byte $C0, $FF ; Draw a single pixel on the second nametable.
	JSR SetPPUADDRFromWord ; write $2C and $00 to $2006
	.byte $2C, $00
	JSR SetPPUSCROLLFromWord ; write $17 and $17 to $2005
	.byte $17, $17
	JSR SetUpSpriteZero
	.byte $41, $C0, $FF, $02
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BEQ FAIL_tRegisterQuirks ; Fail the test if the sprite zero hit did not occur.
	; and for test integrity, let's intentionally miss a sprite zero hit.
	JSR SetUpSpriteZero
	.byte $40, $C0, $FF, $02
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BNE FAIL_tRegisterQuirks ; Fail the test if the sprite zero hit did not occur.
	INC <ErrorCode
	
	;;; Test 2 [t Register Quirks]: If you write to PPUSCROLL before writing to PPUADDR, the resulting scroll values are slightly incorrect ;;;
	; the ppu's t register is 15 bits.
	; yyy NN YYYYY XXXXX
	; XXXXX = coarse X scroll
	; YYYYY = coarse Y scroll
	; NN = nametable select
	; yyy = fine Y scroll.
	
	; writing to address $2006 will update all 15 bits.
	; writing to address $2005 will update bits 0 to 4 on the first write, and on the second write, bits 5 to 9 as well as bits 12 to 14.
	; (and tangentially related, writing to $2000 updates bits 10 and 11)
	
	; In other words, after writing to $2005, writing to $2006 will overwrite everything written except the fine X scroll.
	
	JSR DisableRendering
	JSR SetPPUSCROLLFromWord ; write $17 and $17 to $2005
	.byte $17, $17
	JSR SetPPUADDRFromWord ; write $2C and $00 to $2006
	.byte $2C, $00
	JSR SetUpSpriteZero
	.byte $56, $C0, $FF, $12
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BEQ FAIL_tRegisterQuirks ; Fail the test if the sprite zero hit did not occur.
	INC <ErrorCode
	;;; Test 3 [t Register Quirks]: Writes to $2005 and $2006 rely on the PPU's `w` register, or "Write Latch". What happens if you alternate writes between $2006 and $2005? ;;;
	; Instead of performing two writes to $2006 then two writes to $2005, let's write once to $2006, twice to $2005, then once to $2006.
	
	JSR DisableRendering
	LDA #$2C
	STA $2006
	; w is now set.
	LDA #$17
	STA $2005
	; w is cleared
	STA $2005
	; w is set again
	LDA #$00
	STA $2006
	
	JSR SetUpSpriteZero
	.byte $51, $C0, $FF, $12
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BEQ FAIL_tRegisterQuirks2 ; Fail the test if the sprite zero hit did not occur.
	INC <ErrorCode
	
	;;; Test 4 [t Register Quirks]: Reversing the order, so we start by writing to $2005, then twice to $2006, ending with another write to $2005 ;;;
	JSR DisableRendering
	LDA #$17
	STA $2005
	; w is now set.
	LDA #$00
	STA $2006
	; w is cleared
	LDA #$2C
	STA $2006
	; w is set again
	LDA #$17
	STA $2005
	
	JSR SetUpSpriteZero
	.byte $41, $C0, $FF, $12
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BEQ FAIL_tRegisterQuirks2 ; Fail the test if the sprite zero hit did not occur.
	INC <ErrorCode
	
	;;; Test 5 [t Register Quirks]: Writing to $2000 also changes the t register, so let's do that between writes to $2006 ;;;


	JSR DisableRendering
	LDA #$20
	STA $2006
	LDA #3
	STA $2000
	LDA #0
	STA $2006
	
	JSR SetUpSpriteZero
	.byte $56, $C0, $FF, $12
	JSR DoSpriteZeroHitTest ; This just renders a full screen and reads from $2002, AND #$40
	BEQ FAIL_tRegisterQuirks2 ; Fail the test if the sprite zero hit did not occur.
	INC <ErrorCode
	;; END OF TEST ;;

	LDA #1
	RTS
;;;;;;;

DoSpriteZeroHitTest:
	JSR WaitForVBlank	
	JSR EnableRendering
	JSR OAMDMAWithPage2
	JSR WaitForVBlank	
	JSR DisableRendering_S
	LDA $2002 ; Read from PPUSTATUS
	AND #$40
	RTS
;;;;;;;

FAIL_tRegisterQuirks2:
FAIL_StaleShiftRegisters:
	JSR WaitForVBlank
	JSR PrintCHR
	.word $2000
	.byte $24, $FF
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_StaleBGShiftRegisters:
	JSR DisableRendering

	;;; Test 1 [Stale BG Shift Registers]: Set things up, and verify Sprite Zero Hits are working ;;;

	JSR ClearNametable2_With24 ; Nametable 2 is polluted from other tests. Since it gets drawn during this test, let's clear it first.
	JSR PrintCHR
	.word $2C00
	.byte $C7, $FF
	JSR PrintCHR
	.word $2000
	.byte $C7, $FF
	JSR SetUpSpriteZero
	.byte $05, $C0, $00, $00 
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	JSR SetPPUSCROLLFromWord
	.byte $00, $00
	LDA #6
	STA <PPUMASK_COPY ; show the leftmost 8 pixels.
	JSR DoSpriteZeroHitTest
	BEQ FAIL_StaleShiftRegisters ; Fail the test if the sprite zero hit did not occur.
	INC <ErrorCode
	;;; Test 2 [Stale BG Shift Registers]: Weed-out false positives. ;;;
	
	JSR SetUpSpriteZero
	.byte $06, $C6, $03, $00 ; This is a specific character that will miss this particular sprite zero hit.
	JSR OAMDMAWithPage2
	JSR Test_StaleShiftRegisters_Run
	BNE FAIL_StaleShiftRegisters
	INC <ErrorCode

	;;; Test 3 [Stale BG Shift Registers]: The background shift registers are not clocked when rendering is disabled, so when re-enabled, the old data is drawn ;;;

	; This test does the following:
	; Place a solid white tile at $2C00
	; Render scanline 6.
	; Somewhere during HBlank, after evaluating that sprite zero is on the next scanline, (somewhere after dot 285), disable rendering.
	; Since the shift registers for the background are not clocked during H-Blank, and the "unused nametable read" from cycles 241 to 248 should read from $2C00...
	; The shift registers for the background should be set up with "11111111 00000000"
	; Since sprite zero is evaluated on the next scanline, somewhere during the next scanline, re-enable rendering.
	; Sprite zero has an X position of 0, which means it will be drawn 0 pixels after rendering is re-enabled.
	; Since the background shift registers are also still set up with "11111111 00000000" the sprite WILL overlap the background, triggering a sprite zero hit.
	
	JSR SetUpSpriteZero
	.byte $06, $C8, $03, $00 ; X = 0. Sprite zero will be drawn immediately after rendering is enabled.
	JSR OAMDMAWithPage2
	JSR Test_StaleShiftRegisters_Run
	BEQ FAIL_StaleShiftRegisters
	INC <ErrorCode

	;;; Test 4 [Stale BG Shift Registers]: This is just testing a quirk of the sprite shifters, and how if rendering wasn't enabled when dot 339 occurs, all sprites are treated as X = 0 ;;;
	JSR SetUpSpriteZero
	.byte $06, $C8, $03, $80 ; X = 80. Sprite zero will be still drawn immediately after rendering is enabled. (Dot 339 occurred while rendering was still disabled)
	JSR OAMDMAWithPage2
	JSR Test_StaleShiftRegisters_Run
	BEQ FAIL_StaleShiftRegisters

	;; END OF TEST ;;
	JSR WaitForVBlank
	JSR PrintCHR
	.word $2000
	.byte $24, $FF
	LDA #1
	RTS
;;;;;;;

FAIL_StaleShiftRegisters2:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

Test_StaleShiftRegisters_Run:
	JSR Sync_ToLine0Dot1 ; This also runs the OAM DMA
	; The PPU is now synced with the CPU.
	; The following instruction will begin on dot 1 of scanline 0.
	
	; And we stall until HBlank of scanline 6.
	JSR ClockslideFromWord
	.word 767
	LDA #0
	NOP
	NOP
	STA $2001 ; Disable rendering. (sprite zero SHOULD be evaluated, such that it will occur next scanline.)

	JSR Clockslide_50 ; wait until HBlank is over.
	JSR Clockslide_20 ; And wait a little more for good measure.
	LDA #$18
	STA $2001 ; Enable rendering.
	; The sprite zero hit should occur before the LDA reads from $2002.
	JSR DisableRendering_S
	LDA $2002
	AND #$40
	RTS
;;;;;;;

TEST_Scanline0Sprites_TimeItRight:
	LDA #0
	STA $3E01 ; disable rendering.

	; OAM DMA repeatedly to keep OAM from decaying.
	
	LDA #$2
	LDX #56
	
TEST_Scanline0Sprites_DMALoop:
	STA $4014
	DEX
	BNE TEST_Scanline0Sprites_DMALoop ; 56 instances of OAM DMA.
	
	JSR ClockslideFromWord ; stall for 354 more cycles
	.word 354

	LDA #$1E
	STA $2001 ; Enable rendering briefly after dot 66 on the pre-render line.
	
	; wait until HBlank after scanline 0
	
	JSR Clockslide_100 ; And stall for 158 more cycles
	JSR Clockslide_50
	NOP
	NOP
	NOP
	NOP
	LDX <$50 ; This is for storing the test results at address $50x after the RTS
	LDA $2002 ; Read PPUSTATUS checking for sprite zero hit.
	AND #$40 ; bitwise AND to just keep bit 6.
	RTS
;;;;;;;

RunScanline0SpriteTest:
	LDA #$80
	STA $2000 ; enable NMI
RunScanline0Sprite_WaitForNMI:
	JMP RunScanline0Sprite_WaitForNMI ; wait for NMI to sync CPU and PPU
	
RunScanline0Sprite_NMI:
	PLA ; remove the NMI's return status and address.
	PLA ; ^
	PLA ; ^
	LDA #0
	STA $2000 ; Disable NMI		
	STA $2003 ; Set OAM Address to $00 just to be safe.
	LDA #$1E  
	STA $2001 ; Enable rendering
	LDA #2
	STA $4014 ; OAM DMA with page 2.
	JSR ClockslideFromWord ; wait for 1918 cycles
	.word 1918
	
	JSR TEST_Scanline0Sprites_TimeItRight ; Time it right to toggle rendering a bunch such that sprite zero appears on scanline 0.
	STA $500, X	
	; And do it again on the following frame so we can collect the data for consecutive frames.
	JSR TEST_Scanline0Sprites_TimeItRight ; Time it right to toggle rendering a bunch such that sprite zero appears on scanline 0.
	STA $501, X
	RTS
;;;;;;;



FAIL_Scanline0Sprites1:
	JMP TEST_Fail

TEST_Scanline0Sprites:
	;;; Test 1 [Sprites On Scanline 0]: Sprites at Y=0 aren't actually drawn at Y=0. ;;;
	; This is just a test to weed out false positives.
	
	JSR DisableRendering
	LDA #0
	TAX
TEST_Scanline0Sprites_ClearPg2: ; clear page 2 (used for OAM DMA) with all zeroes!!!
	STA $200, X
	INX
	BNE TEST_Scanline0Sprites_ClearPg2

	JSR SetUpSpriteZero ; And set up sprite zero in this way.
	.byte $00, $C6, $03, $80
	; CHR $C6 is a single pixel on row 5:
	;
	; . . . . . . . .
	; . . . . . . . .
	; . . . . . . . .
	; . . . . . . . .
	; . . . . . . . .
	; # . . . . . . .
	; . . . . . . . .
	; . . . . . . . .

	JSR PrintCHR
	.word $2000
	.byte $24, $FF ; Draw tile $24 at $2000 (empty square)
	JSR PrintCHR
	.word $2010
	.byte $C0, $FF ; Draw tile C0 at $2010 (a single pixel)
	
	JSR ResetScroll
		
	JSR WaitForVBlank ; Wait for vblank
	JSR EnableRendering
	JSR OAMDMAWithPage2
	JSR WaitForVBLSpriteZeroHit; Wait for vblank and load A with $2002.6
	BNE FAIL_Scanline0Sprites1 ; If the sprite zero hit *DID* occur, the test has failed, since a Y coordinate of 0 should draw the sprite on scanline 1.
	INC <ErrorCode
	
	;;; Test 2 [Sprites On Scanline 0]: Under specific circumstances, a sprite can be drawn on scanline 0 ;;;
	; Well, as it turns out, sprites *can* be drawn on scanline 0.
	; See https://forums.nesdev.org/viewtopic.php?t=26291
	
	; In summary, OAM data can be drawn on scanline 0, since the pre-render line is treated as scanline 5 for the in-range checks occurring during dots 256 to 319
	; (evaluated as line (261 & 255) = scanline 5. That's also why CHR $C6 (the character used for sprite zero during this test) has a single pixel on row 5.)
	; This results in the existing data in secondary OAM being put into the sprite shifters on the pre-render line. (only if the sprite is "in-range" of scanline 5.)
	; The data in secondary OAM would either exist due to the previous frame's scanline 239, or whatever was in secondary OAM before rendering was disabled. (F-Blank)

	LDA #$4C ; Set up NMI routine, since I'm using the NMI to sync the CPU and PPU.
	STA $700
	LDA #Low(RunScanline0Sprite_NMI)
	STA $701
	LDA #HIGH(RunScanline0Sprite_NMI)
	STA $702

	; This subroutine will basically verify that a sprite zero hit is occurring on scanline 0.

	JSR RunScanline0SpriteTest ; The test occurs in this subroutine. I use a subroutine so I can change very few things and run the same code again.
	
	LDA #2
	STA <$50 ; this is used to keep these test results in a different address than the previous two results.
	JSR DisableRendering

	JSR PrintCHR
	.word $2010
	.byte $24, $FF ; Draw tile $24 at $2010 (empty square)
	JSR PrintCHR
	.word $2000
	.byte $C0, $FF ; Draw tile C0 at $2000 (a single pixel)

	JSR ResetScroll
	JSR Clockslide_29780

	; The pre-render line skips the last dot, resulting in an interesting side effect.
	; The first pixel of the sprite shift registers gets drawn at x=0 instead of the intended x position. 
	; The 7 remaining pixels are drawn as normal, but shifted left by 1 pixel.
	;
	; Basically, this will cause an alternating pattern, where on one frame the sprite on scanline 0 will be shifted at x=0, and on the next frame it will not.
	; I'm going to verify this behavior by checking if the sprite zero hit alternates each frame.
	;
	; Let's run this test again for sprite zero hits at X=0 now.

	JSR RunScanline0SpriteTest ; The test occurs in this subroutine again. (The nametable was modified.)

	JSR WaitForVBlank

	JSR PrintCHR
	.word $2000
	.byte $24, $FF
	JSR ResetScroll
	JSR DisableRendering_S

	; And now we evaluate the results!!!
	; $500 and $501 are the first test results, where we're looking for a sprite zero hit where X=$80
	; $502 and $503 are the second test results, where we're looking for a sprite zero hit where X=$00
	; On an RP2C02, there should be one passing test from each set, and one failing test from each set. (50% chance split for which one passes.)
	; On an RP2C03, there should be two passing from the first set, and two failing from the second set.

	LDA $500
	ORA $501
	BEQ FAIL_Scanline0Sprites ; if neither test passed, that's a fail!
	INC <ErrorCode
	
	LDA $500
	EOR $501 ; Did any of these fail?
	BEQ Scanline0Sprites_RGB
	; non-RGB detected. Check the second set of tests.
	;;; Test 3 (Composite) [Sprites On Scanline 0]: On a composite PPU, alternating frames should draw a single pixel of sprite zero at X=0 instead of the expected X position of the object ;;;	
	
	LDA $502
	ORA $503
	BEQ FAIL_Scanline0Sprites ; if neither test passed, that's a fail!
	; And verify that only 1 from this set passed.

	; Final confirmation. The results MUST either be 40 00 00 40, or 00 40 40 00
	; If you are failing this test, use the debug menu or a custom RAM watch to see what values you have.
	
	LDA $502 ; Address $502
	EOR $503 ; Does NOT match address $503
	BEQ FAIL_Scanline0Sprites
	LDA $500 ; Address $500
	EOR $502 ; does NOT match address $502
	BEQ FAIL_Scanline0Sprites
	LDA $500 ; Address $500
	CMP $503 ; DOES match address $503
	BNE FAIL_Scanline0Sprites
	LDA $501 ; Address $501
	CMP $502 ; DOES match address $502
	BNE FAIL_Scanline0Sprites
	
	; GG, that's a verified composite PPU
	LDA RunningAllTests
	BNE Scanline0Sprites_SkipComp
	LDA #0
	STA <dontSetPointer
	JSR WaitForVBlank						; Wait for VBlank so we're not updating the nametable out of VBlank.
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2330
	.byte "Composite PPU Detected", $FF
	JSR ResetScroll
Scanline0Sprites_SkipComp:

	;; END OF TEST ;;
	LDA #5
	RTS
;;;;;;;

FAIL_Scanline0Sprites:
	JMP TEST_Fail

Scanline0Sprites_RGB:
	;;; Test 3 (RGB) [Sprites On Scanline 0]: On an RGB PPU, no sprite zero hits should occur at x=0 ;;;

	LDA $502
	ORA $503
	BNE FAIL_Scanline0Sprites ; if either test passed, that's a fail!
	; GG, that's a verified RGB PPU
	LDA RunningAllTests
	BNE Scanline0Sprites_SkipRGB
	LDA #0
	STA <dontSetPointer
	JSR WaitForVBlank						; Wait for VBlank so we're not updating the nametable out of VBlank.
	JSR PrintTextCentered 					; And write the following message to address $2370.
	.word $2370
	.byte "RGB PPU Detected", $FF
	JSR ResetScroll
Scanline0Sprites_SkipRGB:

	;; END OF TEST ;;
	LDA #9
	RTS
;;;;;;;

TEST_CHRROMIsNotWritable:
	;;; Test 1 [CHR ROM is not Writable]: If this cartridge has CHR ROM (instead of CHR RAM) writing to the ppu address range of $0000 to $1FFF does nothing. ;;;
	JSR DisableRendering         ; Just to make sure I don't take too long to perform writes to the PPU, let's disable rendering.
	JSR PrintCHR                 ; I've used this function a lot in this ROM, but just so we're clear on what happens
	.word $0000	                 ; It's essentially going to run: LDA #$00, STA $2006, LDA #$00, STA $2006
	.byte $5A, $FF               ; And then run LDA #$5A, STA $2007. This function cannot draw tile $FF, as that is used as the terminator.
	                             ; In other words, we attempt to write #$5A to CHR ROM at address $0000.
	JSR ReadPPUADDRFromWord      ; And this subroutine will essentially run:
	.byte $00, $00               ; LDA #$00, STA $2006, LDA #$00, STA $2006
	                             ; But most importantly, using these functions saves bytes. It costs a ton of cpu cycles, but that's not a concern here.
	STA $500                     ; Store the result for later.
	JSR PrintCHR                 ; Just in case your emulator fails this test, let's write the correct value back to address $0000
	.word $0000	                 ; Otherwise you might have visual bugs after the test. It also might break one of the sprite zero hit tests? I hope not though.
	.byte $00, $FF               ; The correct value being $00.
	                             ; And now let's evaluate the test results.
	LDA $500                     ; We stored the results at $500.
	BNE FAIL_CHRROMIsNotWritable ; If the value read wasn't $00, fail the test.
	;; END OF TEST ;;
	LDA #1                       ; A value of 1 means the test passed.
	RTS                          ; And the test is complete. (Rendering will automatically be re-enabled.)
;;;;;;;

FAIL_RenderingFlagBehavior:
	JSR TEST_RenderingFlagBehaviorCleanUp
FAIL_CHRROMIsNotWritable:
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_RenderingFlagBehavior:
	;;; Test 1 [Rendering Flag Behavior]: If you are rendering exclusively sprites, the background shift registers are still advancing, and being populated. ;;;
	; Test 1, disable rendering during h-blank where it's safe, after the shift registers would be set up with [00000000 00000000]
	; then, somewhere in the middle of the scanline, enable rendering within 16 dots of a sprite zero hit.
	; This sprite zero hit will miss, since the shift registers never had a chance to be populated. That's our control group to weed-out false positives.
	; We repeat this experiment, but we only disable rendering the background, keeping sprites active. This time, the sprite zero hit will occur!

	JSR DisableRendering
	JSR PrintCHR
	.word $200F
	.byte $FE, $FE, $FF ; two solid white boxes at X= $78
	JSR SetUpSpriteZero 
	.byte $00, $C0, $00, $80 ; Single dot on scanline 1, X = 80
	JSR ResetScroll
	
	LDA #$00 ; Disable rendering entirely
	STA <$50
	JSR TEST_RenderingFlagBehavior1
	BNE FAIL_RenderingFlagBehavior ; The sprite zero hit should not have occurred.
	INC <ErrorCode

	;;; Test 2 [Rendering Flag Behavior]: And now we confirm the theory by only disabling the background in the exact same situation, causing the sprite zero hit to occur. ;;;

	LDA #$10 ; only render sprites
	STA <$50
	JSR TEST_RenderingFlagBehavior1
	BEQ FAIL_RenderingFlagBehavior ; The sprite zero hit should have occurred.
	INC <ErrorCode
	
	;;; Test 3 [Rendering Flag Behavior]: Likewise, sprite evaluation will occur even if only the background is enabled. ;;;
	; Sprites will be disabled until a few ppu cycles before the sprite zero hit.
	; The sprite zero hit cannot happen unless both sprites and the background are being rendered.
	LDA #$08 ; only render background
	STA <$50
	JSR TEST_RenderingFlagBehavior3
	BEQ FAIL_RenderingFlagBehavior ; The sprite zero hit should have occurred.

	JSR TEST_RenderingFlagBehaviorCleanUp

	;; END OF TEST ;;
	LDA #1
	RTS
;;;;;;;

TEST_RenderingFlagBehavior1:
	JSR Sync_ToLine0Dot1
	JSR Clockslide_100
TEST_RenderingFlagBehaviorMerged:
	LDA $0050         ; This address holds the value we want to write to $2001 for this test. (Intentionally using absolute addressing to waste 1 CPU cycle.)
	STA $3E01         ; This write occurs at ppu dot 322 of scanline 0.
	JSR Clockslide_41 ; The sprite zero hit will occur in about 48 CPU cycles, so we need to enable rendering *just* before that.
	LDA #$1E          ; Enable the background and sprites
	STA $3E01         ; Using a mirror of $2001.
	NOP               ; Stall for a few CPU cycles for good measure
	LDA $2002         ; And read from $2002
	AND #$40          ; bitwise AND to just keep the sprite zero hit info.
	RTS
;;;;;;;

TEST_RenderingFlagBehavior3:
	JSR Sync_ToPreRenderDot324 ; It's actually syncing to (scanline 0, dot 1) - 18 ppu cycles.
	LDA #$08 ; only render the background.
	STA $2001; This should get written on (scanline 0, dot 1) - 3 ppu cycles.
	JSR Clockslide_50
	JSR Clockslide_47
	JMP TEST_RenderingFlagBehaviorMerged
;;;;;;;

TEST_RenderingFlagBehaviorCleanUp:
	JSR DisableRendering
	JSR PrintCHR
	.word $200F
	.byte $24, $24, $FF ; two solid white boxes at X= $78
	RTS
;;;;;;;

FAIL_InternalDataBus:
	JMP TEST_Fail


TEST_InternalDataBus:
	;;; Test 1 [Internal Data Bus]: Verify Open Bus. ;;;
	LDX #$10
	LDA $41F8, X
	CMP #$41
	BNE FAIL_InternalDataBus
	
	; A copy/paste of DMA + Open Bus.
	
	JSR DMASync_50CyclesRemaining	; sync DMA
	JSR Clockslide_47
	LDA $4000 ; <------- [Opcode] [Operand1] [Operand2] [*DMA*] [Read]
	BNE FAIL_InternalDataBus
	
	INC <ErrorCode
	
	;;; Test 2 [Internal Data Bus]: Verify that the External Data Bus can not change the Internal Data Bus. ;;;
	; This test will trigger a DMC DMA during a read from $4015. More specifically, we'll be reading index $15 of the DPCM Sample as well!
	; This sample will have bit 5 set.
	; This does NOT set bit 5 of the $4015 read, as that is set exclusively by the Internal Data Bus.
	
	; The internal data bus is updated during every read/write, while the external data bus is updated on every read/write EXCEPT for *reads* from address $4015.
	
	JSR TEST_InternalDataBus_Sync ; Sync the DMC DMA to be between the operands and the read from memory, using index $15 of the sample.
	NOP
	NOP
	NOP
	NOP
	LDA $4015 ; [Opcode] [Operand] [Operand] {DMC DMA} [Read from $4015]
	AND #$20  ;                              This DMC DMA does not update the internal data bus. Only the external one. Hence the read from $4015 not reflecting the DMA's read in bit 5.
	BNE FAIL_InternalDataBus
	
	INC <ErrorCode
	
	;;; Test 3 [Internal Data Bus]: Verify that the Internal Data Bus can not change the External Data Bus. ;;;
	
	LDX #$16
	LDA $40FF, X ; [Opcode] [Operand] [Operand] [Read from $4015] [Read from Open Bus]
	AND #$10     ; The DMC bit of a $4015 read should still be set. But alas, that only updates the internal data bus, so the read from open bus on the following cycle will still be $40 from the high byte opearnd.
	BNE FAIL_InternalDataBus
	
	;; END OF TEST ;;	
	
	LDA #1
	RTS
;;;;;;;



TEST_InternalDataBus_Sync:
	JSR DMASync_50CyclesRemaining
	LDA #2		;+2
	STA $4013	;+4 sample length = #2 * 16 + 1 = 33 (or $21 in hex)
	LDA #$BB	;+2
	STA $4012	;+4 Sample address is $EEC0 ($21 copies of $60. I just needed something with bit 5 set.)
	LDA #$4F	;+2
	STA $4010	;+4 fastest rate. (also loop, so it refreshes the address and length)
	LDX #$0	;+2
	
	; 30 CPU cycles left.
	JSR Clockslide_30
	; DMA that reloads all the stuff.
	; Next DMA in 428 cycles
	LDA #$00
	STA $4017	; Keep the interrupt flag set, but refresh the timer.
	JSR ClockslideFromWord
	.word 404
	
	LDX #$15
TEST_InternalDataBus_Loop:
	; Next DMA in 8 cycles
	NOP
	NOP
	NOP
	NOP
	NOP
	JSR ClockslideFromWord
	.word 413
	DEX
	BNE TEST_InternalDataBus_Loop
	    ; DMA in 9 cycles.
	RTS ; -6. So the DMA is now in 3 cycles.
;;;;;;;;

FAIL_BGSerialIn:
	JSR WaitForVBlank
	JSR SetUpDefaultPalette
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;

TEST_BGSerialIn:
	;;; Test 1 [BG Serial In]: Pre-test, verify sprite zero hits. ;;;
	; To be honest, this is an insane test that makes a sprite zero hit occur when the nametable is entirely translucent pixels.
	; We just need to confirm that the sprite zero hit doesn't happen :)
	JSR DisableRendering       ; Disable rendering so the following can happen even out of vblank.
	JSR ClearNametable2_With24 ; Clear nametable 2 with tile $24 (empty tiles)
	JSR SetUpSpriteZero        ; Prepare sprite zero with the following values:
	.byte $00, $C0, $03, $92   ; Single dot on scanline 1, X = 92
	JSR PrintCHR               ; Update the color palette so the visual artifacts of this test are visible.
	.word $3F0D                ; Starting with index 01 of palette 3:
	.byte $0F, $30, $26, $FF   ; Black, White, Red. (terminator byte)
	JSR SetPPUADDRFromWord     ; Move t register to $2C00
	.byte $2C, $00             ; 
	JSR EnableRendering        ; Enable rendering.
	JSR WaitForVBlank          ; Wait for vblank. The prep work is now complete.
	
	JSR WaitForVBLSpriteZeroHit; Wait for vblank and load A with $2002.6
	BNE FAIL_BGSerialIn        ; If a sprite zero hit did somehow occur, fail the test.
	INC <ErrorCode             ; And increment the error code to 2.
	
	;;; Test 2 [BG Serial In]: Can we make a sprite zero hit occur on an empty nametable by preventing the BG shift registers from loading pattern data? ;;;
	; The background shift registers are loaded with pattern data every 8 ppu cycles. (from the range of dots 0 to 255, and dots 320 to 335)
	; If you were to disable rendering just before the data would be loaded, and re-enable rendering just after the data would have been loaded, you could draw the Serial Input values for the shift registers.
	; Let's have a quick crash course on the timing of this all, and what the shift registers are doing. (https://www.nesdev.org/wiki/PPU_signals)
	; On dots 0 through 255, (and dots 320 through 335) the PPU:
	; reads from the nametable       (dot % 8 == 0 and 1), 
	; reads from the attribute table (dot % 8 == 2 and 3), 
	; reads from the pattern table   (dot % 8 == 4 and 5), 
	; reads from the pattern table   (dot % 8 == 6 and 7). 
	;
	; So what are the background shift registers doing during this time?
	; The background shift registers are shifted on all of these cycles.
	; So for instance, using the example [00110011 00110011]...
	; would be shifted left to the value [01100110 01100110].
	; The lowest bit (the new value shifted in on the right) is a 0 for the low bit plane, and a 1 for the high bit plane.
	; So if this was the high bit plane, using the example [00110011 00110011]...
	; instead the value would be shifted left to the value [01100110 01100111].
	
	; Since the data read from the pattern tables is loaded into the shift registers on (dot % 8 == 7),
	; If we disable rendering on (dot % 8 == 6) and re-enable rendering on (dot % 8 == 0), then we can draw a large amount of these '1' bits that keep getting shifted in.
	;
	; Keep in mind, writes to $2001 don't happen immediately when the CPU writes there, and has a delay of 2 to 5 ppu cycles, depending on the ppu and the clock alignments.
	; This just means that it's really tedious to test for this, since (depending on the ppu or the alignment) the writes to disable/enable rendering could happen in most of the range form dots 0 to 7.

	JSR Sync_ToPreRenderDot324 ; It's actually syncing to (scanline 0, dot 1) - 18 ppu cycles.
	JSR Clockslide_100         ; I'm going to stall until a specific ppu cycle.
	JSR Clockslide_49          ; Somewhere, middle of the screen-ish, after a few scanlines.
	LDY #120                   ; Y only ticks down in 2/3rds of the iterations in the upcoming loop. This will run 180 times.
	LDX #3                     ; Since there are 113.666 cpu cycles per scanline, I run 114, 114, then 113 in a repeating pattern. This keeps the action relatively in the same place each scanline.
TEST_BGSerialIn_Loop:
	LDA #$0   ; (counting ppu cycles % 8)                        ; +2
	STA $3E01 ; disable rendering (4-5-6)                        ; +4 = 6   ; Additional comment: Writing to a mirror of $2001. This prevents a hardware issue where the wrong value is written to the ppu register for a single ppu cycle.
	LDA #$1E  ; (7-0-1) (2-3-4)                                  ; +2 = 8
	STA $2001 ; (5-6-7) (0-1-2) (3-4-5) (6-7-0) enable rendering ; +4 = 12  ; Additional comment: The write to $2001 happens on ppu dot%8 == 6, but adding the smallest known delay of 2 brings us to dot%8 == 0.
	JSR Clockslide_50                                            ; +50 = 62 ; Additional comment: The rest of this incredibly sloppy loop here is just counting cycles to make this happen in approximately the same place next scanline.
	JSR Clockslide_37                                            ; +37 = 99
	DEX                                                          ; +2 = 101
	BNE TEST_BGSerialIn_WasteACycle                              ; +2 or 3 = 103 or 104
	LDX #3                                                       ; +2 = 105
	NOP                                                          ; +2 = 107
	LDA <$00                                                     ; +3 = 110
	JMP TEST_BGSerialIn_Loop                                     ; +3 = 113
TEST_BGSerialIn_WasteACycle:
	DEY                                                          ; +2 = 106
	BEQ TEST_BGSerialIn_Exit ; Exit the loop if Y = 0.           ; +2 = 108
	LDA <$00                                                     ; +3 = 111
	JMP TEST_BGSerialIn_Loop                                     ; +3 = 114
TEST_BGSerialIn_Exit:
	LDA $2002                ; Anyway, I could've just done that once instead of across the entire screen, but it was suggested to make it more visible.
	AND #$40                 ; Keep in mind, this value should show up as a white line, (color %10 of palette %11) instead of red, color %11 of palette %11.
	BEQ FAIL_BGSerialIn2     ; So we check if a sprite zero hit occurred, masked away everything but the sprite zero hit flag, and fail the test if no hit occured.
	;; END OF TEST ;;

	JSR WaitForVBlank        ; Wait for vblank...
	JSR SetUpDefaultPalette  ; Fix the color palette.
	LDA #1                   ; Return 1 to indicate a pass.
	RTS
;;;;;;;
FAIL_BGSerialIn2:
	JMP FAIL_BGSerialIn
;;;;;;;;;;;;;;;;;

VerifySprOverflowFlag:
	JSR sprOverflow_Setup
	JSR EnableRendering	; Enable both the background and sprites.
	JSR Clockslide_3000 ; wait long enough for these to render.
	LDA $2002
	AND #$20 ; Bit 5 holds the sprite overflow flag
	RTS
;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;                ENGINE                   ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
		
	.org $ED40	
DPCM_Sample_05:
	.byte $05, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05
	.byte $05
		
MarkTestToSkip:
	STX <Copy_X
	LDA <menuCursorYPos           ; A = which test from the current suite
	ASL A				          ; Double A, since we're reading a 2-byte word from a list of 2-byte words.
	TAX
	
	LDA <suitePointerList+1,X
	CMP #3	; if the page used to store the results is page 3 instead of page 4, it's a DRAW test. Forbid skipping it.
	BEQ MarkTestToSkip_RTS
	
	LDA <suitePointerList,X	      ; read the low byte of where to store the test results.
	STA <TestResultPointer        ; and store it in RAM
	LDA <suitePointerList+1,X     ; read the high byte of where to store the test results.
	STA <TestResultPointer+1      ; and store it in RAM next to the low byte.
	
	LDY #0                        ; set up Y for the upcoming indirect reads.
	LDA [TestResultPointer],Y     ; check if this test is already marked to be skipped.
	CMP #$FF                      ; If the "test results" are $FF, we need to clear it to zero.
	BEQ MarkTestToUnSkip
	LDA #$FF                      ; Mark this test to be skipped by storing $FF in the results.
	STA [TestResultPointer],Y
	BNE MarkTestToSkip_UpdateNametable	
MarkTestToUnSkip:
	LDA #0                        ; Mark this test as not-yet-ran.
	STA [TestResultPointer],Y
MarkTestToSkip_UpdateNametable:
	LDX <menuCursorYPos
	JSR DrawTEST
	JSR UpdateTESTAttributes
	LDA <AutomateTestSuite        ; I use AutomateTestSuite when pressing B to mark all tests on a suite to be skipped.
	BNE MarkTestToSkip_RTS
	JSR HighlightTest
MarkTestToSkip_RTS:
	LDX <Copy_X
	RTS
;;;;;;;

SkipSuiteName:
	LDA [AllTestMenuTestNameOffsetLo],Y ; Read from the pointer
	INY
	CMP #$FF
	BNE SkipSuiteName
	TYA
	CLC
	ADC <AllTestMenuTestNameOffsetLo
	STA <AllTestMenuTestNameOffsetLo
	BCC SkipSuiteName0
	INC <AllTestMenuTestNameOffsetHi ; If needed, INC the high byte
SkipSuiteName0:
	RTS
;;;;;;;

AddYToNameOffset: ; This function adds the A register to the word at $0000
	TYA
	CLC
	ADC #4
	BCC AddYToNameOffset0
	INC <AllTestMenuTestNameOffsetHi ; If needed, INC the high byte
AddYToNameOffset0:
	CLC
	ADC <AllTestMenuTestNameOffsetLo
	STA <AllTestMenuTestNameOffsetLo
	BCC AddYToNameOffset1
	INC <AllTestMenuTestNameOffsetHi ; If needed, INC the high byte
AddYToNameOffset1:
	RTS
;;;;;;;

SetUpSpriteZero:
	JSR CopyReturnAddressToByte0
	LDY #0
SetUpSpriteZero_Loop:
	LDA [$0000], Y
	STA $200, Y
	INY
	CPY #$4
	BNE SetUpSpriteZero_Loop
	JSR FixRTS
	RTS
;;;;;;;

	.org $EDC0	; Superfluous .org, as there are zero bytes of padding here.
DPCM_Sample_90:
	.byte $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90
	.byte $90
	
DMASyncWithXX_Start: ; I moved this to a subroutine so I can save bytes.
	PHA
	LDA #$4F ; loop, max speed.
	STA $4010
	LDA #0
	STA $4011 ; minimum value of DMC
	PLA
	STA $4012 ; Sample address.
	LDA #0
	STA $4013 ; 1 byte length.
	LDA #$14
	STA $4015 ; Start the DMC DMA loop
	RTS
;;;;;;;
DMASyncWithXX_End: ; I moved this to a subroutine so I can save bytes.
	LDA #$0F ; don't loop, continue at max speed. +2 (9)
	STA $4010 
	JSR Clockslide_300 ; Note to self, do not try to optimize with ClockslideFromWord.
	JSR Clockslide_40  ; ^
	JSR Clockslide_19
	RTS
;;;;;;;

SetPPUSCROLLFromWord:	; pretty much the same as SetPPUADDRFromWord, but it writes to $2005.
	STA <$FF
	STY <$FE
	JSR CopyReturnAddressToByte0
	LDA $2002
	LDY #0
	LDA [$0000],Y
	STA $2005
	INY
	LDA [$0000],Y
	STA $2005
	INY
	JSR FixRTS
	LDY <$FE
	LDA <$FF
	RTS
;;;;;;;

DMASyncWith40:
	; This function very reliably exits with exactly 50 CPU cycles until the DMA occurs.
	; However, it relies on open bus behavior, with the consequence of an infinite loop if not correctly emulated.
	LDA #$F8 ; Sample address $FE00.
	JSR DMASyncWithXX_Start
DMASync40_Loop:
	LDA $5000 ; Open bus! Either we will read $40 from the high byte, or $00 from the DMA.
	;	[Read AD] [Read 00] [Read 40] [DMA PUT (1)] [DMA GET (2)] [DMA PUT (3)] [DMA GET (4)] [Read open bus (5)]
	CMP #$40
	BNE DMASync40_Loop ; If the DMA occurs, LDA $5000 will read $40 (Setting zero flag) ; +2 (7)
	JMP DMASyncWithXX_End ; Set the sample to non-looping, restore A, and clockslide a bit.

LSM_CopySuitePointerToByte0: ; I moved this subroutine over here to make space. It's relatively far from where it gets used, but now there's zero bytes of padding here between this routine and the .org
	LDA <suitePointer
	STA <$00
	LDA <suitePointer+1
	STA <$01
	RTS
;;;;;;


	.org $EE40 
DPCM_Sample_68:
	.byte $68, $68, $68, $68, $68, $68, $68, $68, $68, $68, $68, $68, $68, $68, $68, $68
	.byte $68

DMASyncWith48:
	; This function very reliably exits with exactly 50 CPU cycles until the DMA occurs.
	; However, it relies on open bus behavior, with the consequence of an infinite loop if not correctly emulated.
	LDA #$BC ; Sample address $EF00.
	JSR DMASyncWithXX_Start
DMASync48_Loop:
	LDA $4000 ; Open bus! Either we will read $40 from the high byte, or $48 from the DMA.
	;	[Read AD] [Read 00] [Read 40] [DMA PUT (1)] [DMA GET (2)] [DMA PUT (3)] [DMA GET (4)] [Read open bus (5)]
	CMP #$48
	BNE DMASync48_Loop ; If the DMA occurs, LDA $4000 will read $48 (Setting zero flag) ; +2 (7)
	JMP DMASyncWithXX_End ; Set the sample to non-looping, restore A, and clockslide a bit.
;;;;;;;
	
DMASyncWith60:
	; This function very reliably exits with exactly 50 CPU cycles until the DMA occurs.
	; However, it relies on open bus behavior, with the consequence of an infinite loop if not correctly emulated.
	LDA #$BB ; Sample address $EEC0.
	JSR DMASyncWithXX_Start
DMASync60_Loop:
	LDA $4000 ; Open bus! Either we will read $40 from the high byte, or $60 from the DMA.
	;	[Read AD] [Read 00] [Read 40] [DMA PUT (1)] [DMA GET (2)] [DMA PUT (3)] [DMA GET (4)] [Read open bus (5)]
	CMP #$60
	BNE DMASync60_Loop ; If the DMA occurs, LDA $4000 will read $60 (Setting zero flag) ; +2 (7)
	JMP DMASyncWithXX_End ; Set the sample to non-looping, restore A, and clockslide a bit.
;;;;;;;
	
DMASyncWithA5:
	; This function very reliably exits with exactly 50 CPU cycles until the DMA occurs.
	; However, it relies on open bus behavior, with the consequence of an infinite loop if not correctly emulated.
	LDA #$BA ; Sample address $EE80.
	JSR DMASyncWithXX_Start
DMASyncA5_Loop:
	LDA $4000 ; Open bus! Either we will read $40 from the high byte, or $A5 from the DMA.
	;	[Read AD] [Read 00] [Read 40] [DMA PUT (1)] [DMA GET (2)] [DMA PUT (3)] [DMA GET (4)] [Read open bus (5)]
	CMP #$A5
	BNE DMASyncA5_Loop ; If the DMA occurs, LDA $4000 will read $A5 (Setting zero flag) ; +2 (7)
	JMP DMASyncWithXX_End ; Set the sample to non-looping, restore A, and clockslide a bit.
;;;;;;;

	.org $EE80	
DPCM_Sample_A5:
	.byte $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5, $A5
	.byte $A5

DMASyncWith68:
	; This function very reliably exits with exactly 50 CPU cycles until the DMA occurs.
	; However, it relies on open bus behavior, with the consequence of an infinite loop if not correctly emulated.
	LDA #$B9 ; Sample address $EE40.
	JSR DMASyncWithXX_Start
DMASync68_Loop:
	LDA $4000 ; Open bus! Either we will read $40 from the high byte, or $68 from the DMA.
	;	[Read AD] [Read 00] [Read 40] [DMA PUT (1)] [DMA GET (2)] [DMA PUT (3)] [DMA GET (4)] [Read open bus (5)]
	CMP #$68
	BNE DMASync68_Loop ; If the DMA occurs, LDA $4000 will read $68 (Setting zero flag) ; +2 (7)
	JMP DMASyncWithXX_End ; Set the sample to non-looping, restore A, and clockslide a bit.
;;;;;;;
	
DMASyncWith90:
	; This function very reliably exits with exactly 50 CPU cycles until the DMA occurs.
	; However, it relies on open bus behavior, with the consequence of an infinite loop if not correctly emulated.
	LDA #$B7 ; Sample address $EDC0.
	JSR DMASyncWithXX_Start
DMASync90_Loop:
	LDA $4000 ; Open bus! Either we will read $40 from the high byte, or $90 from the DMA.
	;	[Read AD] [Read 00] [Read 40] [DMA PUT (1)] [DMA GET (2)] [DMA PUT (3)] [DMA GET (4)] [Read open bus (5)]
	CMP #$90
	BNE DMASync90_Loop ; If the DMA occurs, LDA $4000 will read $90 (Setting zero flag) ; +2 (7)
	JMP DMASyncWithXX_End ; Set the sample to non-looping, restore A, and clockslide a bit.
;;;;;;;
	
DMASyncWith05:
	; This function very reliably exits with exactly 50 CPU cycles until the DMA occurs.
	; However, it relies on open bus behavior, with the consequence of an infinite loop if not correctly emulated.
	LDA #$B5 ; Sample address $EDC0.
	JSR DMASyncWithXX_Start
DMASync05_Loop:
	LDA $4000 ; Open bus! Either we will read $40 from the high byte, or $05 from the DMA.
	;	[Read AD] [Read 00] [Read 40] [DMA PUT (1)] [DMA GET (2)] [DMA PUT (3)] [DMA GET (4)] [Read open bus (5)]
	CMP #$05
	BNE DMASync05_Loop ; If the DMA occurs, LDA $4000 will read $05 (Setting zero flag) ; +2 (7)
	JMP DMASyncWithXX_End ; Set the sample to non-looping, restore A, and clockslide a bit.
;;;;;;;

	.org $EEC0	
DPCM_Sample_60:
	.byte $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60
	.byte $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60, $60
	.byte $60

	.org $EF00	
DPCM_Sample_48:
	.byte $48, $48, $48, $48, $48, $48, $48, $48, $48, $48, $48, $48, $48, $48, $48, $48
	.byte $48

; I moved this answer key over here to save space.
TEST_2007StressTest_Key: ; This is every other byte from the data. Honestly a real shame half the bytes are affected by analogue behavior.
	.byte $02, $C0, $46, $46, $03, $C0, $06, $06
	.byte $04, $C1, $6C, $6C, $05, $C1, $60, $60
	.byte $06, $C1, $60, $60, $07, $C1, $06, $06
	.byte $08, $C2, $66, $66, $09, $C2, $66, $66
	.byte $0A, $C2, $24, $24, $0B, $C2, $66, $66
	.byte $0C, $C3, $66, $66, $0D, $C3, $64, $64
	.byte $0E, $C3, $60, $60, $0F, $C3, $60, $60
	.byte $10, $C4, $66, $66, $11, $C4, $66, $66
	.byte $12, $C4, $18, $18, $13, $C4, $0C, $0C
	.byte $14, $C5, $6C, $6C, $15, $C5, $60, $60
	.byte $16, $C5, $76, $76, $17, $C5, $72, $72
	.byte $18, $C6, $66, $66, $19, $C6, $7C, $7C
	.byte $1A, $C6, $3C, $3C, $1B, $C6, $7C, $7C
	.byte $1C, $C7, $3C, $3C, $1D, $C7, $7E, $7E
	.byte $1E, $C7, $66, $66, $1F, $C7, $66, $66
	.byte $00, $C0, $3C, $3C, $01, $C0, $18, $18
	.byte $02, $00, $FF, $FF, $00, $00, $FF, $FF
	.byte $00, $00, $FF, $FF, $00, $00, $FF, $FF
	.byte $00, $00, $FF, $FF, $00, $00, $FF, $FF
	.byte $00, $00, $FF, $FF, $00, $00, $FF, $FF
	.byte $00, $C0, $66, $66, $01, $C0, $38, $38
	.byte $02, $02
	
; 5 bytes of padding.
	
	.org $EFC0
TEST_DMC_ConflictsSample:
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	; yes, the sample does technically include the first byte at $F000, but the test that uses this sample doesn't care.
	.org $F000

	; It is important that this function doesn't move around and cause branches to start crossing page boundaries.
Sync_ToPreRenderDot324:
	; Syncing the CPU to dot 1 of Line 0 is not very easy, since there's the even/odd frame skipping dot 0 issue.
	SEI
	LDA #$00
	STA $4017 ; enable the frame counter IRQ. (Used to determine get/put cycle later)
	JSR WaitForVBlank
	JSR New_VBL_Sync
	; (this function syncs to cycle 0 of scanline 241)
	; However, we do not know if this is an even or an odd frame.
	; If this is an even frame and rendering is enabled, dot 0 is skipped, which means the next VBlank would be 1 dot earlier.
	; VBlank flag is set on cycle 1 of scanline 241.
	; Each scanline has 341 cycles, and there are 262 scanlines. 341*262 = 89342
	; Which means there is either 29780.33 or 29780.66 CPU cycles until next VBlank.
	; So to verify if this is an even or odd frame, we [enable rendering, wait 1 frame, disable rendering, wait 1 frame] 3 times.
	; At which point, the VBlank flag will be set exactly 1 CPU cycle later on odd frames than on an even frame.
	; This tells us what the alignment is, at which point we can stall for precise amounts of CPU cycles to line things up depending on if this is even or odd.
	JSR EnableRendering
	JSR Clockslide_29780
	JSR DisableRendering
	JSR Clockslide_29780
	
	JSR EnableRendering
	JSR Clockslide_29780
	JSR DisableRendering
	JSR Clockslide_29780

	JSR EnableRendering
	JSR Clockslide_29780
	JSR DisableRendering
	JSR Clockslide_29780
	; Okay, after all that has occurred, we are either on:
	; Scanline 241, cycle 205 (ODD FRAME)
	; Scanline 241, cycle 208 (EVEN FRAME)
	;
	; Keep rendering disabled.
	; Wait until a few cycles before VBlank, then read from $2002.
	; There's either:
	; (89342 - (341+205)) = 88796 PPU Cycles, or 29598.66 CPU cycles (ODD FRAME)
	; (89342 - (341+208)) = 88793 PPU Cycles, or 29597.66 CPU cycles (EVEN FRAME)
	; So let's stall for 29595 Cycles and go from there.
	JSR ClockslideFromWord
	.word 29595
	; 2.66 or 3.66 cycles to go.
	LDA $2002
	PHA
	JSR ClockslideFromWord
	.word 1791

	PLA
	BPL Sync_ToLine0Dot1_Odd
Sync_ToLine0Dot1_Even:
	; 13.33 CPU cycles
	LDA <$00
	; Current objective: Determine if we are on a "get" or "put" cycle.
	LDA #0
	LDX #0
	.byte $1F
	.word $4015 ; SLO $4015, X
	; if this next cycle is a "put", A = $00. If this next cycle is a "get" A = $80.
	; if the write to $4014 is on a "put" cycle, then there's a 1 cycle delay.
	PHA
	LDA #2
	STA $4014
	PLA
	BMI Sync_ToLine0Dot1_Get
Sync_ToLine0Dot1_Get:
	JSR EnableRendering
	RTS
Sync_ToLine0Dot1_Odd:
	; 11.33 CPU cycles
	NOP
	NOP
	JSR ClockslideFromWord
	.word 59560
	; Current objective: Determine if we are on a "get" or "put" cycle.
	LDA #0
	LDX #0
	.byte $1F
	.word $4015 ; SLO $4015, X
	; if this next cycle is a "put", A = $00. If this next cycle is a "get" A = $80.
	; if the write to $4014 is on a "put" cycle, then there's a 1 cycle delay.
	PHA
	LDA #2
	STA $4014
	PLA
	BMI Sync_ToLine0Dot1_Get2
Sync_ToLine0Dot1_Get2:
	JSR EnableRendering
	RTS
;;;;;;;

Sync_ToLine0Dot1:
	JSR Sync_ToPreRenderDot324
	RTS
;;;;;;;

Sync_ToSpriteFlagsClearing:
	; see TEST_2002FlagTiming
	SEI
	LDA #$00
	STA $4017 ; enable the frame counter IRQ. (Used to determine get/put cycle later)
	; We actually want to sync to the moment the sprite flags are cleared, rather than vblank beginning.
	; This will be a lot easier if we use the sprite overflow flag, rather than sprite zero hit.
	; Right now, page 7 should be all zeroes, which is convenient, because if used a OAM data that would set the sprite overflow flag.
	JSR WaitForVBlank ; rough VBL sync. We are somewhere between dot 25, and dot 47. Assume 47 since that's the extreme that's ahead.
	LDA #7
	STA $4014
	JSR DisableRendering
	; Assume we're on scanline 245, dot 336.
	; Aim for the end of the CPU read occurring on scanline 0 dot 1.
	
	JSR ClockslideFromWord
	.word 1914
	LDA <$00
	LDX #0
Sync_ToSpriteFlagsClearingLoop:
	LDA #$08
	NOP
	STA $2001 ; rendering enabled on dot 321 of scanline 0. (this first time this is ran, at least.)
	JSR ReadFrom2002WithExactTiming
	TYA
	AND #$20
	STA <$50 ; stalling for 3 cycles without changing flags.
	NOP
	NOP
	NOP
	NOP
	BNE Sync_ToSpriteFlagsClearingLoop
	
	LDA #0
	LDX #0
	.byte $1F
	.word $4015 ; SLO $4015, X
	; if this next cycle is a "put", A = $00. If this next cycle is a "get" A = $80.
	; if the write to $4014 is on a "put" cycle, then there's a 1 cycle delay.
	PHA
	LDA #2
	STA $4014
	PLA
	BMI Sync_TSFC_Get
Sync_TSFC_Get:	
	RTS
;;;;;;;

; Just a ton of helper functions letting me save some bytes in the tests, and also key functions for loading and navigating the main menu.

EnableRendering:; Enables rending both sprites and background. Does not affect the other mask flags.
	PHA
	LDA <PPUMASK_COPY
	ORA #$18
	STA <PPUMASK_COPY
	STA $2001
	PLA
	RTS
;;;;;;;

EnableRendering_BG:; Enables rending the background. Does not affect the other mask flags.
	PHA
	LDA <PPUMASK_COPY
	ORA #$08
	STA <PPUMASK_COPY
	STA $2001
	PLA
	RTS
;;;;;;;

EnableRendering_S:; Enables rending sprites. Does not affect the other mask flags.
	PHA
	LDA <PPUMASK_COPY
	ORA #$10
	STA <PPUMASK_COPY
	STA $2001
	PLA
	RTS
;;;;;;;

EnableFullRendering:; Enables rending both sprites and background, and the 8 pixel mask. Does not affect the other mask flags.
	PHA
	LDA <PPUMASK_COPY
	ORA #$0E
	STA <PPUMASK_COPY
	STA $2001
	PLA
	RTS
;;;;;;;

DisableRendering:; Disables rending both sprites and background. Does not affect the other mask flags.
	PHA
	LDA <PPUMASK_COPY
	AND #$E7
	STA <PPUMASK_COPY
	STA $2001
	PLA
	RTS
;;;;;;;

DisableRendering_BG:; Disables rending the background. Does not affect the other mask flags.
	PHA
	LDA <PPUMASK_COPY
	AND #$F7
	STA <PPUMASK_COPY
	STA $2001
	PLA
	RTS
;;;;;;;

DisableRendering_S:; Disables rending sprites. Does not affect the other mask flags.
	PHA
	LDA <PPUMASK_COPY
	AND #$EF
	STA <PPUMASK_COPY
	STA $2001
	PLA
	RTS
;;;;;;;

EnableNMI:; Enables the NMI. Does not affect the other PPUCRTL flags.
	PHA
	LDA <PPUCTRL_COPY
	ORA #$80
	STA <PPUCTRL_COPY
	STA $2000
	PLA
	RTS
;;;;;;;

DisableNMI:; Disables the NMI. Does not affect the other PPUCRTL flags.
	PHA
	LDA <PPUCTRL_COPY
	AND #$7F
	STA <PPUCTRL_COPY
	STA $2000
	PLA
	RTS
;;;;;;;

ResetScroll_2C00:; sets the PPU "v" register to $2C00
	LDA #$2C
	.byte $CD ; CMP Absolute to skip the next two byte. This .byte $CD is effectively a 1-byte long "branch two bytes"
ResetScroll:; sets the PPU "v" register to $2000
	LDA #$20
	CMP $2002
	STA $2006	; Update high byte of v to $20
	LDA #$00
	STA $2006   ; Update low byte of v to $00
	STA $2005	; Update fine X scroll with $00
	STA $2005	; Update fine Y scroll with $00
	RTS
;;;;;;;

ClearNametable:; Overwrites the nametable from $2000 to $2FFF with $24. Attribute tables in this area are cleared to $00
	PHA
	JSR SetPPUADDRFromWord
	.byte $20, $00
	LDA #$24
	LDX #$10 ; Okay, so I'm honestly being pretty lazy here (let's just say I was optimizing for fewer bytes rather than cpu cycles)
	LDY #$00
NTLoop1:
	STA $2007
	DEY
	BNE NTLoop1
	DEX
	BNE NTLoop1
	; Now set up the attributes properly
	JSR SetPPUADDRFromWord
	.byte $23, $C0
	LDA #$00
	LDX #$40
NTLoop2:
	STA $2007
	DEX
	BNE NTLoop2
	; And the other attributes
	JSR SetPPUADDRFromWord
	.byte $2F, $C0
	LDA #$00
	LDX #$40
NTLoop3:
	STA $2007
	DEX
	BNE NTLoop3
	PLA
	RTS
;;;;;;;

ClearRAMExceptPage3: ; Clears RAM from $0000 to $07FF, except leaving $0300 through $3FF untouched.
	; page 3 is where I'm keeping the uninitialized RAM values, so don't clear that.
	; also don't clear the stack, ha.
	LDA #0
	LDX #0
ClearRamLoop:
	STA <$00,X
	;STA $200,X Briefly after ClearRAMExceptPage3 runs, I run a routine overwriting page 2 with all FF's.
	STA $400,X
	INX
	BNE ClearRamLoop
	; flow into the code that clears the rest on RAM.
ClearPage5: ; Page 5 is reserved for RAM used by tests. It's a good idea to clear this before any tests.
	LDA #0
	LDX #0
ClearPage5Loop:
	STA $500,X
	STA $600,X ; it also clears page 6. (The IRQ Vector points to $600, but there are no IRQs by default. Any test needing this space should initialize it during the test)
	STA $700,X ; it also clears page 7. (The NMI vector points to $700, but the NMI routine is set up again at the end of any tests, so don't worry)
	INX
	BNE ClearPage5Loop
	; let's also clear $50 - $6F on the zero page. also $20 to $2F
ClearPage5ZPLoop:
	STA <$20,X
	STA <$50,X
	STA <$60,X
	INX
	CPX #$10
	BNE ClearPage5ZPLoop
	RTS
;;;;;;;

ClearPage2: ; Page 2 is reserved for OAM. Let's clear it with FFs.
	STX <Copy_X	; Keep a copy of X
	LDA #$FF
	LDX #0
ClearPage2Loop: ; There is no need to unroll/optimize this loop. The bytes saved is worth more than the cpu cycles saved.
	STA $200,X
	INX
	BNE ClearPage2Loop
	LDX <Copy_X ; restore X
	RTS
;;;;;;;

PrintText:
	; Following a JSR here should be .word $HiLo (the target PPU Address)
	; And following that .word should be a string "Hello World!" and a terminator, $FF
	; This function updates the return address, skipping the word and bytes.
	; Print the string (bytes) at the target PPU Address (word).
	STA <Copy_A	; Keep a copy of the A, X, and Y registers
	STY <Copy_Y	; ^
	STX <Copy_X	; ^
	LDA <dontSetPointer
	BNE PT_dontSetPointer
	JSR CopyReturnAddressToByte0
	LDY #1
	LDA $2002
	LDA [$0000],Y ; Read from the pointer
	STA <$03
	DEY
	LDA [$0000],Y
	STA <$04
	LDA #02
	JSR AddAToByte0
PT_dontSetPointer:
	LDA <$03
	STA $2006
	LDA <$04
	STA $2006
PTloop:
	LDA [$0000],Y
	BPL PTloop_Cont
	CMP #$FF
	BEQ PTpostLoop
	JSR PrintTextSpecialString
	JMP PTloop
	
PTloop_Cont:
	TAX
	LDA AsciiToCHR-32, X ; convert from ascii to my 0123456789ABCDEFGHI... format
	LDX <HighlightTextPrinted
	BEQ PT_SkipHighlight
	ORA #$80
PT_SkipHighlight:
	STA $2007
	INY
	BNE PTloop ; Branch always to the loop
PTpostLoop:	
	INY
	LDA <dontSetPointer
	BNE PTskipFixRTS
	JSR FixRTS
	LDY <Copy_Y	; Restore Y
PTskipFixRTS:
	LDX <Copy_X ; Restore X
	LDA <Copy_A ; Restore A
	RTS
;;;;;;;


PrintTextSpecialString:
	; If the character we're reading is from a special list, we need to substitute it.
	; This was a byte-saving measure so I didn't have the string "absolute" or "zeropage" in the ROM dozens of times.
	AND #$7
	TAX
	STY <$40
	LDY PrintTextSpecLengths, X
	STY <$41 ; It's okay to use this, since it will be set to 0 by the time this routine is through.
	LDY PrintTextSpecOffsets, X
PT_SpecialCharLoop:
	LDA PrintTextSpecialStrings, Y
	TAX
	LDA AsciiToCHR-32, X ; convert from ascii to my 0123456789ABCDEFGHI... format
	LDX <HighlightTextPrinted
	BEQ PT_SkipHighlight1
	ORA #$80
PT_SkipHighlight1:
	STA $2007
	INY
	DEC <$41
	BNE PT_SpecialCharLoop
	LDY <$40
	INY
	RTS
;;;;;;;

PrintTextSpecialStrings:
	.byte " indirect"
	.byte " zeropage"
	.byte " absolute"
	.byte " immediate"
	.byte "Unofficial Instructions: "

PrintTextSpecOffsets:
	.byte 0, 9, 18, 27, 37
PrintTextSpecLengths:
	.byte 9, 9, 9, 10, 25

PrintTextCentered:
	; Following a JSR here should be .word $HiLo (the target PPU Address)
	; And following that .word should be a string "Hello World!" and a terminator, $FF
	; This function updates the return address, skipping the word and bytes.
	; Print the string (bytes) at the target PPU Address (word), except center the text to the middle of the screen.
	STA <Copy_A
	STY <Copy_Y
	STX <Copy_X
	LDA <dontSetPointer
	BNE PTC_dontSetPointer
	JSR CopyReturnAddressToByte0
	LDY #1
	LDA $2002
	LDA [$0000],Y ; Read from the pointer
	STA <$03
	DEY
	LDA [$0000],Y
	STA <$04
	LDA #02
	JSR AddAToByte0
	; Get length of the string.
PTC_dontSetPointer:
	LDY #$FF
	LDA #$0
	STA <$40
PTCGetLength:
	INY
	LDA [$0000],Y
	BPL PTCGetLength
	CMP #$FF
	BEQ PTCGetLength_Exit
	STY <$42
	AND #$7
	TAX
	LDY PrintTextSpecLengths, X
	TYA
	STA <$40
	LDY <$42
	JMP PTCGetLength
	
		
PTCGetLength_Exit:
	LDA <$04 ; take pointer low byte
	AND #$E0  ; remove low 5 bits
	ORA #$10  ; add bit 5
	STA <$04
	TYA
	CLC
	ADC <$40 ; If we encountered a special string, we need to add 9 to the length.
	LSR A ; divide length by 2
	EOR #$FF ; make negative
	CLC
	ADC #01
	CLC
	ADC <$04 ; Add the low byte
	STA <$04
	LDA <$03
	STA $2006
	LDA <$04
	STA $2006	
	LDY #0
PTCloop:
	LDA [$0000],Y
	BPL PTCloop_Cont
	CMP #$FF
	BEQ PTCpostLoop
	JSR PrintTextSpecialString
	JMP PTCloop
	
PTCloop_Cont:
	TAX
	LDA AsciiToCHR-32, X ; convert from ASCII to my 0123456789ABCDEFGHI... format
	LDX <HighlightTextPrinted
	BEQ PTC_SkipHighlight
	ORA #$80
PTC_SkipHighlight:
	STA $2007
	INY
	BNE PTCloop ; Branch always to the loop
PTCpostLoop:	
	INY
	LDA <dontSetPointer
	BNE PTCskipFixRTS
	JSR FixRTS
	LDY <Copy_Y
PTCskipFixRTS:
	LDX <Copy_X
	LDA <Copy_A
	RTS
;;;;;;;

Print32Bytes:
	; Following a JSR here should be .word $HiLo (the target PPU Address)
	; And following that word should be a second .word, acting as the "target address"
	; print the 32 bytes found at the target address at the target PPU address.
	JSR CopyReturnAddressToByte0
	LDA $2002
	LDY #$01
	LDA [$0000],Y ; update PPUADDR
	STA $2006
	STA <$02
	DEY
	LDA [$0000],Y
	STA $2006
	STA <$03
	LDA #02
	JSR AddAToByte0	
	LDA [$0000],Y ; copy new pointer to $04 and $05
	STA <$04
	INY
	LDA [$0000],Y ; copy new pointer to $04 and $05
	STA <$05	
	LDY #0	
	LDX #0
P32Loop:
	LDA [$0004],Y	
	PHA ; get left nybble
	AND #$F0
	LSR A
	LSR A
	LSR A
	LSR A
	STA $2007	
	PLA ; get right nybble
	AND #$0F
	STA $2007
	LDA $2007 ; add a space
	INX
	CPX #08
	BNE P32SkipADDR
	LDX #0
	LDA <$03
	CLC
	ADC #$20
	STA <$03
	BCC P32SkipADDRHi
	INC <$02
P32SkipADDRHi:
	LDA <$02
	STA $2006
	LDA <$03
	STA $2006
P32SkipADDR:
	INY
	CPY #32
	BNE P32Loop
	; post loop
	LDY #02
	JSR FixRTS
	RTS
;;;;;;;

PrintCHR:	; Pretty much the same thing as "PrintText" but don't convert from ASCII.
	LDA <dontSetPointer
	BNE PChr_dontSetPointer
	JSR CopyReturnAddressToByte0
	LDY #1
	LDA $2002
	LDA [$0000],Y ; Read from the pointer
	STA <$03
	DEY
	LDA [$0000],Y
	STA <$04
	LDA #02
	JSR AddAToByte0
PChr_dontSetPointer:
	LDA <$03
	STA $2006
	LDA <$04
	STA $2006
PChrloop:
	LDA [$0000],Y
	CMP #$FF
	BEQ PChrpostLoop
	STA $2007
	INY
	BNE PChrloop ; Branch always to the loop
PChrpostLoop:	
	INY
	LDA <dontSetPointer
	BNE PChrskipFixRTS
	JSR FixRTS
PChrskipFixRTS:
	RTS
;;;;;;;

InitializeSpriteZero:	; Sets address $200 through $203 to the values found in the 4 bytes following the JSR to this subroutine.
	; This also adjusts the return address.
	JSR CopyReturnAddressToByte0
	LDY #0
InitializeSpriteZeroLoop:
	LDA [$0000],Y
	STA $200,Y
	INY
	CPY #4
	BNE InitializeSpriteZeroLoop
	JSR FixRTS
	RTS
;;;;;;;

InitializeSpriteX:	; Sets address $200+X*4 through $203+X*4 to the values found in the 4 bytes following the JSR to this subroutine.
	; This also adjusts the return address.
	JSR CopyReturnAddressToByte0
	LDA #$02
	STA <$03
	TXA
	ASL A
	ASL A
InitializeSpriteReUseThisForOAMAddrX:
	STA <$02
	LDY #0
InitializeSpriteXLoop:
	LDA [$0000],Y
	STA [$0002],Y
	INY
	CPY #4
	BNE InitializeSpriteXLoop
	JSR FixRTS
	RTS
;;;;;;;

InitializeOAMAddrX:; Sets address $200+X through $203+X to the values found in the 4 bytes following the JSR to this subroutine.
	; This also adjusts the return address.
	JSR CopyReturnAddressToByte0
	LDA #$02
	STA <$03
	TXA
	JMP InitializeSpriteReUseThisForOAMAddrX
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

Read32NametableBytes:	; This is ran immediately after power on, and these values are stored for future printing in the "VRAM at power on" test.
	LDA #$2C
	STA $2006
	LDA #$00
	STA $2006
	LDA $2007	
	LDX #0
ReadNametableLoop:	
	LDA $2007
	STA PowerOnVRAM, X
	INX
	CPX #$20
	BNE ReadNametableLoop
	RTS
;;;;;;;

ReadPaletteRAM: ; This is ran immediately after power on, and these values are stored for future printing in the "Palette RAM at power on" test.
	LDA #$3F
	STA $2006
	LDA #$00
	STA $2006	
	LDX #0
ReadPalLoop:	
	LDA $2007
	STA PowerOnPalette, X
	INX
	CPX #$20
	BNE ReadPalLoop
	RTS
;;;;;;;

DefaultPalette:	; The default palette for the main menu.
	.byte $2D,$2D,$30,$30,$0F,$00,$30,$21,$0F,$26,$26,$26,$0F,$2D,$2D,$0F
	.byte $2D,$30,$30,$30,$0F,$30,$30,$30,$0F,$30,$30,$30,$0F,$26,$26,$26
AllTestMenuPalette:	; The color palette used in the results screen of the all-test-menu.
	.byte $2D,$30,$30,$30,$0F,$21,$21,$21,$0F,$26,$26,$26,$0F,$26,$06,$21
	.byte $2D,$30,$30,$30,$0F,$31,$31,$31,$0F,$30,$30,$30,$0F,$30,$30,$30	
SetUpAllTestMenuPalette:
	LDY #$20
	.byte $9D ; CMP Absolute (skip the upcoming LDY)
SetUpDefaultPalette: ; This function overwrites palette RAM with the values in the above table.
	LDY #0
	LDA #$3F
	STA $2006
	LDA #$00
	STA $2006
	LDX #0
SetUpPaletteLoop:
	LDA DefaultPalette,Y
	STA $2007
	INY
	INX
	CPX #32
	BNE SetUpPaletteLoop
	RTS
;;;;;;;
	
;;; CopyReturnAddressToByte0 ;;;
; Several helper functions have a series of bytes following them that need to be read to adjust how the function runs.
; For instance, JSR PrintText has a .word, and a string+terminator following a .byte
; This function just takes the return address from the previous JSR instruction, adds 1 to it, and stores both bytes in a word at address $0000.
; That way, you can easily run LDA ($0000), Y to read the bytes that followed the JSR instruction.
; NOTE: This will corrupt the stack. see FixRTS below.
; NOTE: If your emulator pushes the wrong return address from RTS, this function will still work, as it was detected and stored in rtsOff.
CopyReturnAddressToByte0: 	
	PLA         ; Pull the return address low byte off the stack.
	STA <$02    ; Store it in RAM so we can restore it at the end of the subroutine.
	PLA         ; Pull the return address high byte off the stack.
	STA <$03    ; Store it in RAM so we can restore it at the end of the subroutine.
	PLA         ; Pull the return address that we are interested in's low byte off the stack.
	STA <$00    ; Store it in RAM at address $0000.
	PLA         ; Pull the return address that we are interested in's high byte off the stack.
	STA <$01    ; Store it in RAM at address $0001.
	LDA <$00    ; Start with the low byte.
	SEC         ; Subtract the difference between what the return address should be and what this emulator actually used.
	SBC <rtsOff ; An accurate emulator will subtract zero, and nothing will change.
	STA <$00    ; Update the low byte if it was changed.
	BCS CPYRTSV ; If subtracting `rtsOff` did not result in a page boundary being crossed, skip ahead.
	DEC <$01    ; If needed, DEC the high byte. Assuming `rtsOff` == 1, this will probably be undone momentarily.
CPYRTSV:        ;	
	INC <$00    ; INC the low byte, since JSR pushes the return address one byte earlier than the data we want to read.
	BNE CPYRTS0 ; Check if the low byte overflowed.
	INC <$01    ; If needed, INC the high byte.
CPYRTS0:        ;
	LDA <$03    ; Restore the return address that we initially pulled off the stack.
	PHA         ; Push the high byte first.
	LDA <$02    ; Read the other half of the return address.
	PHA         ; Then push the low byte.
	RTS         ; And return!
;;;;;;;;;;;;;;;;;

;;; AddAToByte0 ;;;
; This function adds the A register to the word at $0000.
; Since many functions pull the return address off and store values at address $0000, it's very convenient to add a number to the word at $0000.
AddAToByte0:    ;
	CLC         ;
	ADC <$00    ; Add address $0000 to the A register.
	STA <$00    ; And store this in address $0000.
	BCC ADDRTS0 ; Check if we overflowed address $0000.
	INC <$01    ; If needed, INC the high byte, address $0001.
ADDRTS0:        ;
	RTS         ;
;;;;;;;;;;;;;;;;;

;;; FixRTS ;;;
; Correct the return address so any stack modifications for other functions won't cause issues.
; The offset you want to add to the return address must be in the Y register.
; Which is convenient, since you were probably running LDA ($0000), Y anyway, so Y should be all set up.
FixRTS:	            ;
	PLA             ; Pull the return address low byte off the stack.
	STA <$02        ; Store it in RAM so we can restore it at the end of the subroutine.
	PLA             ; Pull the return address high byte off the stack.
	STA <$03        ; Store it in RAM so we can restore it at the end of the subroutine.
	DEY             ; The RTS address needs to be -1 of the following instruction.
	TYA             ; We want to add Y to address $0000, so let's transfer Y to A.
	JSR AddAToByte0 ; Add A to $0000.
	LDA <$01        ; Push address $0000 back to the stack as a return address.
	PHA             ; Push the high byte first.
	LDA <$00        ; Read the low byte.
	CLC             ; Add the difference between what the return address should be and what this emulator actually used.
	ADC <rtsOff     ; An accurate emulator will add zero, and nothing will change.
	PHA             ; Push the low byte.
	LDA <$03        ; Add back the return address from this function.
	PHA             ; Push the high byte first.
	LDA <$02        ; Read the other half of the return address.
	PHA             ; Then push the low byte.
	RTS             ; And return!
;;;;;;;;;;;;;;;;;;;;;

LoadSuiteMenuNoRendering:	; This only sets up the pointers for tests and results, as well as menuHeight, without any updates to the nametable. Used in the "run every test in the ROM" subroutine.
	STY <Copy_Y
	JSR LSM_CopySuitePointerToByte0
	; Address $0000 is now the suite pointer.
	LDY #0
	; The first part of a suite is the name, which we aren't rendering here, so let's keep looking until we find $FF.
LSMNR_Loop1:
	LDA [$0000], Y
	INY
	CMP #$FF
	BNE LSMNR_Loop1
	JSR LSM_AddYToSuitePointer
	; Now that we're past the name of the suite, we need to loop over every entry for a page.
	; the format is: Name, $FF, ResultPointer, TestPointer
	; If the first byte of Name is $FF, then we loaded everything in a page.
	LDX #0
	STX <Copy_X
LSMNR_Loop2:
	LDY #0
	JSR LSM_CopySuitePointerToByte0
	; Check if we're done with the page.
	LDA [$0000], Y
	CMP #$FF
	BNE LSMNR_SkipExit
	LDA <Copy_X
	LSR A
	STA <menuHeight
	LDY <Copy_Y
	RTS	
LSMNR_SkipExit:
	; Alright, let's skip this string.
	LDY #0
LSMNR_Loop3:
	LDA [$0000], Y
	INY
	CMP #$FF
	BNE LSMNR_Loop3
	JSR LSM_AddYToSuitePointer
	JSR LSM_CopySuitePointerToByte0
	LDY #0
	LDX <Copy_X
	JSR LSM_ReadSuiteRow
	INX	
	STX <Copy_X
	; Y = 4.
	JSR LSM_AddYToSuitePointer
	JMP LSMNR_Loop2
;;;;;;;;;;;;;;;;;;;

LSM_ReadSuiteRow:
	LDA [$0000], Y
	STA <suitePointerList, X
	INY
	INX
	LDA [$0000],Y
	STA <suitePointerList, X
	INY
	DEX
	LDA [$0000],Y
	STA <suiteExecPointerList, X
	INY
	INX
	LDA [$0000],Y
	STA <suiteExecPointerList, X
	INY
	RTS
;;;;;;;

LSM_AddYToSuitePointer:
	TYA
	CLC
	ADC <suitePointer
	STA <suitePointer
	BCC LSM_AddYSkipInc
	INC <suitePointer+1
LSM_AddYSkipInc:
	RTS
;;;;;;;

LoadSuiteMenu: ; Print a list of tests to run. If these tests have been ran before, print the results too!
	; assume the beginning of the suite is currently stored at suitePointer
	; print the name of the suite.
	; set up the PPU address to $2070	
	LDA #$20
	STA <$03
	LDA #$70
	STA <$04
	LDA #01
	STA <dontSetPointer
	;suitepointer is already set up, so...
	JSR LSM_CopySuitePointerToByte0
	JSR PrintTextCentered
	; set up the PPU address to $20A8
	LDA #$20
	STA <$03
	LDA #$A8
	STA <$04
	LDX #0
LSM_Loop:
	; add Y to suitePointer
	JSR LSM_AddYToSuitePointer
	LDA <$04
	CLC
	ADC #$40
	STA <$04
	BCC LSM_SkipInc2
	INC <$03
LSM_SkipInc2:
	JSR LSM_CopySuitePointerToByte0
	LDY #0
	LDA [$0000],Y
	CMP #$FF
	BNE LSM_DontExitLoop
	TXA
	LSR A
	STA menuHeight
	RTS
LSM_DontExitLoop:
	JSR PrintText
	; then store the test results pointer
	JSR LSM_ReadSuiteRow
	DEX	
	; let's also update the attribute tables before prepping X for the next loop.
	TXA
	PHA
	LSR A
	TAX
	JSR DrawTEST	

	JSR UpdateTESTAttributes
	PLA
	TAX
	INX
	INX	
	JMP LSM_Loop
;;;;;;;;;;;;;;;;
	
DrawTEST:	; This will print "TEST", "PASS", "FAIL x" or "...." depending on if the test has yet to be ran, passed, failed, or currently in progress.
	STY <$FE
	STX <$FD
	; relocate the PPU v register
	JSR GetVRegisterByXIndexForMenu
	; read the test results
	TXA
	ASL A
	TAX	
	LDY #4
	LDA <suitePointerList+1,X ; check if we're using page 3 or page 4 for these results.
	CMP #3
	BNE DrawTEST_NotDRAW
	LDA #4
	BNE DrawTEST_Print ; Branch always.
DrawTEST_NotDRAW: ; some tests say "DRAW" instead of "TEST". These say "TEST" though.
	LDA [suitePointerList,X]
	CMP #$FF ; If the error code is $FF, we skip this test in the all-test-mode.
	BNE DrawTEST_NotSkip
	LDA #5
	BNE DrawTEST_Print ; Branch always.
DrawTEST_NotSkip:
	STA <ErrorCode
	; 0 = "TEST"
	; 1 = "PASS"
	; 2 = "FAIL"
	; 3 = "...." for a test in progress.
	; 4 = "DRAW"
	; 5 = "SKIP"
	;;;;;;;;;;;;
	AND #$3 ; bits 0 and 1 hold the results. Bits 3+ hold error codes for printing what failed.
DrawTEST_Print:
	TAX
	TAY
	LDA TestPassFailBlend,Y
	JSR DrawTEST_PrintStep
	LDA TestPassFailBlend+6,Y
	JSR DrawTEST_PrintStep
	LDA TestPassFailBlend+12,Y
	JSR DrawTEST_PrintStep
	LDA TestPassFailBlend+18,Y
	JSR DrawTEST_PrintStep
	AND #$3
	CMP #2 ; check if we failed.
	BNE DrawTESTEraseErrorCode
	; we failed, so print an error code.
	LDA #$24
	STA $2007
	LDA <ErrorCode
	AND #$FC
	LSR A
	LSR A
DrawTESTEnd:
	STA $2007	
	LDY <$FE
	LDX <$FD
	RTS
DrawTESTEraseErrorCode:
	LDA #$24
	STA $2007
	BNE DrawTESTEnd
;;;;;;;

DrawTEST_PrintStep:
	TAY
	LDA AsciiToCHR-32,Y
	STA $2007
	TXA
	TAY
	RTS
;;;;;;;



UpdateTESTAttributes: ; This will update the attributes for the test results "PASS", or "FAIL x", so they can be colored differently.
	STY <$FE
	STX <$FD
	TXA
	ASL A
	TAX
	LDA <suitePointerList+1,X ; check if we're using page 3 or page 4 for these results.
	LDX <$FD
	CMP #3
	BNE UpdateTESTAttributes_NotDRAW	
	RTS
UpdateTESTAttributes_NotDRAW:
	; convert the x value to the attribute address, and determine top/bottom.
	LDA #$23
	STA <byte8
	STA $2006
	INX
	TXA
	AND #$FE
	; n = ((x+1)/2)
	ASL A
	ASL A
	; n *= 8
	CLC
	ADC #$C8
	; $23c8 + n
	STA <byte9
	STA $2006	
	LDA $2007
	LDA $2007
	STA <suiteAttributeCopy
	LDA $2007
	STA <suiteAttributeCopy+1
	LDA <byte8
	STA $2006
	LDA <byte9
	STA $2006
	; is this top or bottom?
	DEX
	TXA
	AND #01
	TAY
	LDA AttributeNybblesInverse, Y
	AND <suiteAttributeCopy
	STA <suiteAttributeCopy
	LDA AttributeNybblesInverse, Y
	AND <suiteAttributeCopy+1
	STA <suiteAttributeCopy+1
	
	; read the test results
	LDX <$FD
	TXA
	CMP #$FF
	BNE UpdateTESTAttributes_NotSkip
	LDA #$03
	BNE UpdateTESTAttributes_Print
UpdateTESTAttributes_NotSkip:
	ASL A
	TAX	
	LDA [suitePointerList,X]
	AND #3
UpdateTESTAttributes_Print:
	TAX	
	; the palette will be the results.
	LDA AttributePaletteNybbles,X
	AND AttributeNybbles, Y
	ORA <suiteAttributeCopy
	STA <suiteAttributeCopy
	LDA AttributePaletteNybbles,X
	AND AttributeNybbles, Y
	ORA <suiteAttributeCopy+1
	STA <suiteAttributeCopy+1
	
	LDA <suiteAttributeCopy
	STA $2007
	LDA <suiteAttributeCopy+1
	STA $2007
	
	LDY <$FE
	LDX <$FD
	RTS
;;;;;;;

HighlightTest:	; Swaps the characters on the nametable from the unhighlighted version to the highlighted version, or vice versa. (flip bit 7)
	JSR GetVRegisterByXIndexForMenu
	LDA $2007
	LDY #$00
CopyTestTextLoop:
	LDA $2007
	STA TESTHighlightTextCopy,Y
	INY
	CPY #$04
	BNE CopyTestTextLoop
	JSR GetVRegisterByXIndexForMenu
	LDY #$00
HighlightLoop:
	LDA TESTHighlightTextCopy,Y
	EOR #$80
	STA $2007
	INY
	CPY #$04
	BNE HighlightLoop
	RTS
;;;;;;;

HighlightPageNumber:	; Swaps the characters on the nametable from the unhighlighted version to the highlighted version, or vice versa. (flip bit 7)
	JSR SetPPUADDRFromWord
	.byte $20, $AA
	LDA $2007
	LDY #$00
HighlightPageNumberLoop:
	LDA $2007
	STA $7F0,Y ; this will get cleared before any tests run, so I don't feel bad for using these bytes here,
	INY
	CPY #$0C
	BNE HighlightPageNumberLoop
	JSR SetPPUADDRFromWord
	.byte $20, $AA
	LDY #$00
HighlightPageTextLoop:
	LDA $7F0,Y ; this will get cleared before any tests run, so I don't feel bad for using these bytes here,
	EOR #$80
	STA $2007
	INY
	CPY #$0C
	BNE HighlightPageTextLoop
	RTS
;;;;;;;

GetVRegisterByXIndexForMenu: ; Sets up the PPU's "v" register to print the name of the test at the right position, based on index X into the suite.
	; $20E1 + $40*X
	; High = ((X+3) >> 2) + 20
	TYA
	PHA
	TXA
	CLC
	ADC #$03
	LSR A
	LSR A
	CLC
	ADC #$20
	STA $2006
	; Low = VRegisterByXIndexLowLUT[X&3]
	TXA
	AND #$03
	TAY
	LDA VRegisterByXIndexLowLUT,Y
	STA $2006
	PLA
	TAY
	RTS
;;;;;;;

ReadPPUADDRFromWord: ; Takes the two bytes after the JSR instruction and stores them in $2006. Then reads $2007 twice.
	STY <$FE
	JSR CopyReturnAddressToByte0
	LDA $2002
	LDY #0
	LDA [$0000],Y
	STA $2006
	INY
	LDA [$0000],Y
	STA $2006
	INY
	JSR FixRTS
	LDY <$FE
	LDA $2007
	LDA $2007
	RTS
;;;;;;;
SetPPUADDRFromWord:	; pretty much the same as ReadPPUADDRFromWord, but it doesn't run LDA $2007 twice at the end.
	STA <$FF
	STY <$FE
	JSR CopyReturnAddressToByte0
	;LDA $2002 
	; Good practices would dictate that I read from $2002 here to reset the w register.
	; However, there are rare situations where I wish to use this subroutine without clearing the vblank flag.
	LDY #0
	LDA [$0000],Y
	STA $2006
	INY
	LDA [$0000],Y
	STA $2006
	INY
	JSR FixRTS
	LDY <$FE
	LDA <$FF
	RTS
;;;;;;;
WriteToPPUADDRWithByte:	; Sets up v then writes n to it, where n is the third byte after the JSR
	STA <$FF
	STY <$FE
	JSR CopyReturnAddressToByte0
	LDA $2002
	LDY #0
WriteToPPUADDRWithByteLoop:
	LDA [$0000],Y
	CMP #$FF
	BEQ WriteToPPUADDRWithByteExit
	STA $2006
	INY
	LDA [$0000],Y
	STA $2006
	INY
	LDA [$0000],Y
	STA $2007
	INY
	JMP WriteToPPUADDRWithByteLoop
WriteToPPUADDRWithByteExit:
	INY
	JSR FixRTS
	LDY <$FE
	LDA <$FF
	RTS
;;;;;;;

DoubleLDA2007:	; There are a few tests that need to read the contents of a PPU address.
	LDA $2007	; and instead of actually writing out LDA $2007 twice (6 bytes)
	LDA $2007	; you can just jump here instead. (3 bytes)
	RTS
;;;;;;;

SetPPUReadBufferToA: ; Sets the value of the PPU Read buffer to A.
	PHA
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	STA $2007
	JSR SetPPUADDRFromWord
	.byte $2C, $00
	LDA $2007
	PLA
	RTS
;;;;;;;

PrepNMI_TimingTests: ; This is re-used in a handful of NMI timing tests.
	LDA #$C8	; INY opcode
	STA $700
	LDA #$40	; RTI opcode
	STA $701
	JSR DisableRendering
	LDX #0
	RTS
;;;;;;;


VRegisterByXIndexLowLUT:	; a look up table used in GetVRegisterByXIndexForMenu
	.byte $E1, $21, $61, $A1

AttributeNybbles:			; Attribute nybbles used in UpdateTESTAttributes
	.byte $F0, $0F
AttributeNybblesInverse:	; Attribute nybbles used in UpdateTESTAttributes
	.byte $0F, $F0
	
AttributePaletteNybbles:	; Attribute nybbles used in UpdateTESTAttributes
	.byte $00, $55, $AA, $FF
	
TestPassFailBlend:			; These are used in DrawTEST. index 0 of each of these spells "TEST". index 1 spells "PASS" and so on.
	.byte "TPF.DS"
	.byte "EAA.RK"
	.byte "SSI.AI"
	.byte "TSL.WP"

NMI_Routine:
	; This is the NMI routine for the main menu.
	JSR ReadController1
	JSR MaskDpadConflicts
	LDA <controller_New
	AND #$20
	BNE NMI_DoDebugStuff
	JMP NMI_NotPressingSelect
NMI_DoDebugStuff:
	; Enter or exit debug mode.
	LDA <DebugMode
	BEQ NMI_EnterDebugMode
	; exiting debug mode.
	LDA #0
	STA <DebugMode
	LDA <PPUCTRL_COPY
	AND #$EF
	STA <PPUCTRL_COPY	; the tiles will use pattern table 2.
	STA $2000
	JSR SetPPUADDRFromWord
	.byte $20, $00
	LDA <PPUMASK_COPY
	AND #$FE
	STA <PPUMASK_COPY
	STA $2001
	JMP NMI_NotPressingSelect
NMI_EnterDebugMode:
	LDA #1
	STA <DebugMode
	LDA <PPUCTRL_COPY
	ORA #$10
	STA <PPUCTRL_COPY ; the tiles will use pattern table 1.
	STA $2000
	JSR DisableRendering
	JSR DisableNMI
	JSR ClearNametable2
	JSR SetPPUADDRFromWord
	.byte $2D, $00
	LDX #0
NMI_EnterDebugModeLoop:
	LDA $500,X
	STA $2007
	INX
	BNE NMI_EnterDebugModeLoop
NMI_EnterDebugModeLoop1:
	LDA $600,X
	STA $2007
	INX
	BNE NMI_EnterDebugModeLoop1
	JSR SetPPUADDRFromWord
	.byte $2C, $A0
	LDX #0
NMI_EnterDebugModeLoop2:
	LDA <$50,X
	STA $2007
	INX
	CPX #$20
	BNE NMI_EnterDebugModeLoop2
	BNE NMI_EnterDebugModeLoop
	JSR SetPPUADDRFromWord
	.byte $2C, $80
	LDX #0
NMI_EnterDebugModeLoop3:
	LDA <$20,X
	STA $2007
	INX
	CPX #$10
	BNE NMI_EnterDebugModeLoop3
	JSR SetPPUADDRFromWord
	.byte $2F, $C0
	; set up attribute bytes.
	LDX #0
	LDA #$FF
NMI_EnterDebugModeLoop4:
	STA $2007
	INX
	CPX #$8
	BNE NMI_EnterDebugModeLoop4
	; next 8, write #F0
	LDA #%11110001
NMI_EnterDebugModeLoop5:
	STA $2007
	INX
	CPX #$10
	BNE NMI_EnterDebugModeLoop5
	; next 32, write #00
	LDA #%00010100
NMI_EnterDebugModeLoop6:
	STA $2007
	INX
	CPX #$30
	BNE NMI_EnterDebugModeLoop6
	; next 8, write #FF again
	LDA #$FF
NMI_EnterDebugModeLoop7:
	STA $2007
	INX
	CPX #$40
	BNE NMI_EnterDebugModeLoop7
	JSR WaitForVBlank
	LDA <PPUMASK_COPY
	ORA #$0A
	STA <PPUMASK_COPY
	STA $2001
	JSR EnableNMI
	JSR SetPPUADDRFromWord
	.byte $2C, $00	
	LDA #0
	STA $2005
	STA $2005
	
NMI_NotPressingSelect:
	LDA <DebugMode
	BEQ NMI_Continue

	RTI	; skip the JSR ResetScroll when in debug mode.
NMI_Continue:
	LDA <menuCursorYPos
	LDX <menuCursorYPos
	BMI NMI_Menu_CursorAtTop
	; cursor is not at the top.
	LDA <controller_New
	AND #$80 ; A
	BEQ NMI_Menu_NotBeginningTest
	; Run test!
	JSR RunTest	
	JMP ExitNMI
NMI_Menu_NotBeginningTest:
	LDA <controller_New
	AND #$40 ; B
	BEQ NMI_Menu_NotSkippingTest
	; Run test!
	JSR MarkTestToSkip	
	JMP ExitNMI
NMI_Menu_NotSkippingTest:
	LDA <controller_New
	AND #$04 ; Down
	BEQ NMI_Menu_NotMovingDown
	INC <menuCursorYPos
	LDA <menuCursorYPos
	CMP <menuHeight
	BNE NMI_Menu_DownNotAtLength
	DEC <menuCursorYPos ; menuCursorYPos = menuHeight-1;
NMI_Menu_DownNotAtLength:
	JSR HighlightTest
	LDX <menuCursorYPos
	JSR HighlightTest
	JMP ExitNMI
	;;;
NMI_Menu_NotMovingDown:
	LDA <controller_New
	AND #$08 ; Up
	BEQ NMI_Menu_NotMovingUp
	; move cursor up
	DEC <menuCursorYPos
	JSR HighlightTest
	LDX <menuCursorYPos
	BMI NMI_Menu_DontPokeTextAgain
	JSR HighlightTest
NMI_Menu_NotMovingUp:
	JMP ExitNMI
NMI_Menu_DontPokeTextAgain:
	JSR HighlightPageNumber	; highlight the "page xx of yy" text.
	JMP ExitNMI
	
	;;;
NMI_Menu_CursorAtTop
	; cursor is at the top. if we press left or right, swap in a different set
	LDA <controller_New
	AND #$01 ; right
	BEQ NMI_Menu_Top_NotPressingRight
	; pressing Right
	LDA <menuTabXPos
	CMP #((EndTableTable - TableTable)/2)-1
	BNE NMI_Menu_SwapSuiteRight_SkipReset
	LDA #$FF
	STA <menuTabXPos
NMI_Menu_SwapSuiteRight_SkipReset:	
	INC <menuTabXPos	
	JSR DrawNewSuiteTable
	JMP ExitNMI
	
NMI_Menu_Top_NotPressingRight:
	LDA <controller_New
	AND #$02 ; left
	BEQ NMI_Menu_Top_NotPressingLeft
	; pressing Left
	LDA <menuTabXPos
	BNE NMI_Menu_SwapSuiteLeft_SkipReset
	LDA #((EndTableTable - TableTable)/2)
	STA <menuTabXPos
NMI_Menu_SwapSuiteLeft_SkipReset:
	DEC <menuTabXPos
	JSR DrawNewSuiteTable
	JMP ExitNMI	
	
NMI_Menu_Top_NotPressingLeft:
	; pressing down moves the cursor to 0.
	LDA <controller_New
	AND #$04 ; down
	BEQ NMI_Menu_Top_NotPressingDown
	LDA #0
	STA <menuCursorYPos
	LDX #0
	JSR HighlightTest
	JSR HighlightPageNumber	; unhighlight it.
NMI_Menu_Top_NotPressingDown:
	; If we press A, let's run every test in the suite automatically!
	LDA <controller_New
	AND #$80 ; A
	BEQ NMI_Menu_Top_NotPressingA
	JSR AutomaticallyRunEveryTestInSuite
NMI_Menu_Top_NotPressingA:
	; If we press B, let's mark every test in the suite to be skipped!
	LDA <controller_New
	AND #$40 ; B
	BEQ NMI_Menu_Top_NotPressingB
	JSR MarkEveryTestInSuiteToSkip
NMI_Menu_Top_NotPressingB:
	; If we press Start, let's run every test in the ROM!
	LDA <controller_New
	AND #$10 ; Start
	BEQ NMI_Menu_Top_NotPressingStart
	JSR AutomaticallyRunEveryTestInROM
	RTI
NMI_Menu_Top_NotPressingStart:
ExitNMI:
	JSR ResetScroll
	RTI
;;;;;;;

AutomaticallyRunEveryTestInSuite: ; This subroutine is used to run every test on a page automatically.
	LDA #1
	STA <AutomateTestSuite        ; The "AutomateTestSuite" variable is used to prevent awkward highlighting of the test results.
	JSR DisableNMI                ; Disable the NMI, since we're not going to want any extra NMI's running in the middle of this.
	LDX #0
AutomaticallyRunEveryTestLoop:    ; This loop runs once per test on a page.
	STX <menuCursorYPos           ; The "menuCursorYPos" variable is used inside RunTest to determine what code to run.
	JSR RunTest                   ; Run the test at this index into the page.
	INX                           ; increment X until X=MenuHeight.
	CPX <menuHeight               ; The "menuHeight" is just how many tests are on a page.
	BNE AutomaticallyRunEveryTestLoop
	LDA #$FF
	STA <menuCursorYPos           ; A "menuCursorYPos" of $FF is the top of the menu. (Highlighting the page number)
	LDA #0
	STA <AutomateTestSuite        ; Disable the "AutomateTestSuite" variable.
	JSR ResetScroll               ; Reset the PPU scroll.
	JSR EnableNMI                 ; And enable the MNI.
	RTS
;;;;;;;

MarkEveryTestInSuiteToSkip:
	LDA #1
	STA <AutomateTestSuite        ; The "AutomateTestSuite" variable is used to prevent awkward highlighting of the test results.
	JSR DisableNMI                ; Disable the NMI, since we're not going to want any extra NMI's running in the middle of this.
	JSR DisableRendering
	LDX #0
MarkEveryTestInSuiteToSkipLoop:    ; This loop runs once per test on a page.
	STX <menuCursorYPos           ; The "menuCursorYPos" variable is used inside RunTest to determine what code to run.
	JSR MarkTestToSkip                   ; Run the test at this index into the page.
	INX                           ; increment X until X=MenuHeight.
	CPX <menuHeight               ; The "menuHeight" is just how many tests are on a page.
	BNE MarkEveryTestInSuiteToSkipLoop
	LDA #$FF
	STA <menuCursorYPos           ; A "menuCursorYPos" of $FF is the top of the menu. (Highlighting the page number)
	LDA #0
	STA <AutomateTestSuite        ; Disable the "AutomateTestSuite" variable.
	JSR ResetScroll               ; Reset the PPU scroll.
	JSR WaitForVBlank
	JSR EnableNMI                 ; And enable the MNI.
	JSR EnableRendering_BG
	RTS
;;;;;;;

SetUpSuitePointer:
	LDA <menuTabXPos
	ASL A
	TAX	
	LDA TableTable,X
	STA <suitePointer
	LDA TableTable+1,X
	STA <suitePointer+1
	RTS
;;;;;;;

DrawNewSuiteTable:	; Draws and prepares the suite, menuTabXPos
	JSR DisableNMI
	JSR DisableRendering
	JSR ClearNametable
	JSR SetUpSuitePointer
	JSR LoadSuiteMenu
	
	JSR DrawPageNumber
	
	; wait for VBlank.
	JSR WaitForVBlank	
	JSR EnableRendering_BG
	JSR EnableNMI
	RTS
;;;;;;;

DrawPageNumber: ; Print "page xx / yy" at the top of the suite.	
	LDA #1
	STA <HighlightTextPrinted
	LDA #00
	STA <dontSetPointer
	JSR PrintText
	.word $20AA
	.byte "Page xx / yy", $FF
	JSR SetPPUADDRFromWord
	.byte $20, $AF
	LDA <menuTabXPos
	CLC
	ADC #1
	CMP #$0A
	BPL DNST_DontAdjustV
	LDA #$A4
	STA $2007
	LDA <menuTabXPos
	CLC
	ADC #1
DNST_DontAdjustV:
	JSR PrintByteDecimal_MinDigits
	JSR SetPPUADDRFromWord
	.byte $20, $B4
	LDA #((EndTableTable - TableTable)/2)
	JSR PrintByteDecimal_MinDigits
	LDA #0
	STA <HighlightTextPrinted
	RTS
;;;;;;;
	
WaitForVBlank:	; This loops until VBlank begins. (updates the VBLank flag of $2002 to be cleared before returning)
	LDA $2002
WaitForVblLoop:
	LDA $2002
	BPL WaitForVblLoop
	RTS
;;;;;;;

ResetScrollAndWaitForVBlank:	; Resets the scroll and then waits for VBlank.
	JSR ResetScroll
	JSR WaitForVBlank
	RTS
;;;;;;;

ReadController1:	; Some "proper" controller reading routine. Should work properly on Famicom as well as NES.
	LDA <controller
	STA <controller_New
	LDA #$01
	STA $4016
	LSR A
	STA $4016
	LDX #$08
RC_Loop:
	LDA $4016
	LSR A
	ROL <controller
	DEX
	BNE RC_Loop
	LDA <controller
	EOR <controller_New
	AND <controller
	STA <controller_New
	RTS
;;;;;;;

ReadControllerInto50_and_A:	; Reads controller port 1 8 times, storing the result in address 50, and also the A register.
	LDX #8	; We're going to read from the controller port 8 times.
ReadControllerInto50_Loop:
	LDA $4016	; This reads the controller port.
	LSR A		; This shifts bit 0 into the carry flag.
	ROL <$50	; and this rotates the carry flag into bit 0 of address $50.
	DEX			; decrement X until X=0
	BNE ReadControllerInto50_Loop
	LDA <$50	; And for good measure, let's load A with the result.
	RTS
;;;;;;;

MaskDpadConflicts:	; If you are holding both left + right, cancel them out. The same applies for up + down,
	LDA <controller
	AND #$F0
	STA <byteF
	LDA <controller
	AND #$0F
	TAY
	LDA DpadConflictMask,Y
	ORA <byteF
	STA <controller
	LDA <controller_New
	AND #$F0
	STA <byteF
	LDA <controller_New
	AND #$0F
	TAY
	LDA DpadConflictMask,Y
	ORA <byteF
	STA <controller_New
	RTS
;;;;;;;
	
DpadConflictMask: ; A LUT for masking the d-pad values.
	.byte $00, $01, $02, $00, $04, $05, $06, $00, $08, $09, $0A, $08, $00, $01, $02, $00

RunTest:
	; This function sets things up, then runs the test.
	; Basically, this makes a bunch of preparations for tests, like clearing page 5 of RAM, halting the NMI, etc.
	STA <Copy_A2                  ; Store the A register
	STY <Copy_Y2                  ; Store the Y register
	STX <Copy_X2                  ; Store the X register
	LDA <RunningAllTests
	BNE RunTest_AllTestSkipNMI    ; If we're currently running all tests the NMI is already disabled, so we don't need to write to $2000 
	JSR DisableNMI	              ; We don't want the NMI occurring during the tests. (and if we do, overwrite the NMI function in RAM before enabling it)
RunTest_AllTestSkipNMI:
	LDX <menuCursorYPos           ; X = which test from the current suite we're running
	TXA
	ASL A                         ; Double X, since we're reading a 2-byte word from a list of 2-byte words.
	TAX
	LDA <suiteExecPointerList,X   ; read the low byte of where the test occurs.
	STA <testAddressPointer       ; and store it in RAM for an indirect JMP.
	LDA <suiteExecPointerList+1,X ; read the high byte of where the test occurs.
	STA <testAddressPointer+1     ; and store it in RAM next to the low byte.
	LDA <suitePointerList,X	      ; read the low byte of where to store the test results.
	STA <TestResultPointer        ; and store it in RAM
	LDA <suitePointerList+1,X     ; read the high byte of where to store the test results.
	STA <TestResultPointer+1      ; and store it in RAM next to the low byte.
	
	LDA <TestResultPointer+1      ; draw tests cannot be marked to be skipped,
	CMP #3                        ; but address $3FF is uninitialized, and might be $FF. 
	BEQ RunTest_SkipSkip          ; So we make sure we never skip Draw tests.
	
	LDY #0                        ; set up Y for the upcoming indirect reads.
	LDA [TestResultPointer],Y     ; check if this test is marked to be skipped.
	CMP #$FF                      ; If the "test results" are $FF, we skip this one.
	BNE RunTest_SkipSkip          ; If we aren't skipping tests, jump over these next few lines.
	JSR ResetScrollAndWaitForVBlank; Wait for vblank, otherwise skipping many tests causes enough time for vblank to end before a future test attempts to draw their status.
	LDA <RunningAllTests
	BNE RunTest_AllTestSkipSkip
	JSR EnableNMI                 ; Enable NMI. (Wait for VBlank pokes $2002, so the NMI doesn't happen here.)
RunTest_AllTestSkipSkip:
	JSR EnableRendering_BG	      ; enable rendering the background. (If skipping the first test in the all-test-mode, the screen would otherwise be blanked until the first non-skipped test.)
	LDY <Copy_Y2                  ; Restore the Y register
	LDX <Copy_X2                  ; Restore the X register
	LDA <Copy_A2                  ; Restore the A register
	RTS                           ; RTS.
	
RunTest_SkipSkip:
	LDA <RunningAllTests          ; Check if this is in the all-test mode.
	BNE RunTest_AllTestSkipDraw1  ; If so, skip updating the status.
	LDA #3	                      ; a value of 3 here is used to draw "...." as the test status.
	STA [TestResultPointer],Y     ; mark this test as "in progress"
	LDX <menuCursorYPos           ; load X for the upcoming subroutines.
	JSR DrawTEST                  ; replace the word "TEST" with "...."
	JSR HighlightTest             ; and highlight it, since the cursor is still here.
	JSR ResetScroll               ; Reset the scroll before the test, since we just modified 'v' inside the previous subroutines.
RunTest_AllTestSkipDraw1:
	LDA #1
	STA <ErrorCode                ; set this to 1 before running any tests.
	STA <initialSubTest           ; Some tests have multiple sets of tests to run, all using the same code. So writing here changes the test value.
	LDA #$80
	STA <Test_UnOp_SP             ; Some tests might modify the stack pointer. The test will use a value of $80 just to be sure it's not overwriting other stack data.
	JSR ClearPage5                ; clear RAM from $500 to $5FF. That RAM is dedicated for running tests, so we want it clean.
	JSR ClearPage2                ; clear page 2 as well.
	JSR WaitForVBlank             ; this makes debugging your own emulator with this ROM much easier, since the test should always begin at the start of a frame.
	LDA #0                        ; Initialize A to 0.
	TAX                           ; Initialize X to 0.
	TAY                           ; Initialize Y to 0.
	JSR PerformTest               ; !! This is where the test occurs. !!
                                  ; The A Register holds the results of the test.
	LDY #0
	STA [TestResultPointer],Y     ; store the test results in RAM.
	STA <Copy_A
	LDA #0
	STA $4015                     ; Disable the DMC.
	LDA <RunningAllTests          ; Check if this is in the all-test mode.
	BNE RunTest_AllTestSkipDraw2  ; If so, skip updating the status.
	JSR DisableNMI	              ; If a test enabled the NMI and forgot to disable it, let's do that real quick before waiting for vblank.
	JSR WaitForVBlank             ; and wait for VBlank before updating the "...." text with the results.
	LDX <menuCursorYPos           ; load X for the upcoming subroutines.
	JSR DrawTEST                  ; draw "PASS" or "FAIL x"
	JSR UpdateTESTAttributes      ; and update the colors for that text.
	LDA <AutomateTestSuite
	BNE RunTest_SkipHighlightResult
	JSR HighlightTest             ; and also highlight it, as the cursor is still there.
RunTest_SkipHighlightResult:
	JSR SetUpNMIRoutineForMainMenu; Recreate the NMI routine JMP, since some tests need their own NMI routine.
	JSR EnableNMI                 ; With the test over, re-enable the NMI
RunTest_AllTestSkipDraw2:         ; If we're running all tests, we don't need the NMI to run.
	JSR DisableRendering_S        ; disable rendering sprites.
	JSR EnableRendering_BG        ; and enable rendering the background. This should still occur during Vblank.
	LDA #0
	STA <dontSetPointer
	LDY <Copy_Y2                  ; Restore the Y register
	LDX <Copy_X2                  ; Restore the X register
	LDA <Copy_A2                  ; Restore the A register
	RTS
;;;;;;;

;;; PerformTest ;;;
; This is an indirect jump. The test will end with an RTS, effective acting as the RTS for this routine.
PerformTest:                 ;
	LDX #0                   ;
	JMP [testAddressPointer] ; Move the PC to the location of the test.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

ClearNametableFrom2240:	; Some "tests" just print a bunch of values on screen around VRAM address $2240.
						; This function simply clears a good amount of VRAM from those tests.
	LDA #$22
	STA $2006
	LDA #$40
	STA $2006
	LDX #$10
	LDA #$24
ClearNTFrom2240Loop:	; I unrolled this loop to save CPU cycles, since I'd like all of this to happen inside VBlank, with time to spare to write more stuff.
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	STA $2007
	DEX
	BNE ClearNTFrom2240Loop
	RTS
;;;;;;;

ClearOverscanNametable:	; some tests draw tiles in the overscan area of the first nametable. This clears that.
	JSR WaitForVBlank
	JSR SetPPUADDRFromWord
	.byte $20, $00
	LDA #$24
	LDX #$32
ClearOverscanNametableLoop1:
	STA $2007
	DEX
	BNE ClearOverscanNametableLoop1
	JSR SetPPUADDRFromWord
	.byte $23, $A0
	LDA #$24
	LDX #32
ClearOverscanNametableLoop2:
	STA $2007
	DEX
	BNE ClearOverscanNametableLoop2
	JSR ResetScroll
	RTS
;;;;;;;


PrintByte:	; Takes the A register and prints each nybble separately as two characters on the nametable at the current "v" address.
	; This doesn't make any stack shenanigans.
	PHA
	PHA
	STX <Copy_X
	AND #$F0
	LSR A
	LSR A
	LSR A
	LSR A
	LDX <HighlightTextPrinted
	BEQ PB_SkipHighlight
	ORA #$80
PB_SkipHighlight:
	STA $2007
	PLA
	AND #$0F
	LDX <HighlightTextPrinted
	BEQ PB_SkipHighlight1
	ORA #$80
PB_SkipHighlight1:
	STA $2007
	LDX <Copy_X
	PLA
	RTS
;;;;;;;

;;; Commented out, since it apparently goes unused. Not a bad idea to keep this around though?
;PrintByteDecimal:	; Takes the A register and prints a decimal representation of that value on the nametable at the current "v" address.
;	; This doesn't make any stack shenanigans.
;	PHA
;	LDX #$FF
;PBD_HundredsLoop:
;	; Calculate the hundreds digit in decimal.
;	INX
;	SEC
;	SBC #100
;	BCS PBD_HundredsLoop
;	; we underflowed. add 100 back.
;	ADC #100
;	PHA
;	TXA
;	LDX <HighlightTextPrinted
;	BEQ PBD_SkipHighlightHundreds
;	ORA #$80
;PBD_SkipHighlightHundreds:
;	STA $2007
;	PLA
;	LDX #$FF
;PBD_TensLoop:
;	; Calculate the hundreds digit in decimal.
;	INX
;	SEC
;	SBC #10
;	BCS PBD_TensLoop
;	; we underflowed. add 10 back.
;	ADC #10
;	PHA
;	TXA
;	LDX <HighlightTextPrinted
;	BEQ PBD_SkipHighlightTens
;	ORA #$80
;PBD_SkipHighlightTens:
;	STA $2007
;	PLA
;	LDX <HighlightTextPrinted
;	BEQ PBD_SkipHighlightOnes
;	ORA #$80
;PBD_SkipHighlightOnes:
;	STA $2007
;	PLA
;	RTS
;;;;;;;

PrintByteDecimal_MinDigits:	; Takes the A register and prints a decimal representation of that value on the nametable at the current "v" address. Removes trailing zeroes.
	; This doesn't make any stack shenanigans.
	PHA
	LDX #1
	STX <PrintDecimalTensCheck
	LDX #$FF
PBDMD_HundredsLoop:
	; Calculate the hundreds digit in decimal.
	INX
	SEC
	SBC #100
	BCS PBDMD_HundredsLoop
	; we underflowed. add 100 back.
	ADC #100
	PHA
	TXA
	BEQ PBDMD_SkipHundredsDigit
	INC <PrintDecimalTensCheck
	LDX <HighlightTextPrinted
	BEQ PBDMD_SkipHighlightHundreds
	ORA #$80
PBDMD_SkipHighlightHundreds:
	STA $2007
PBDMD_SkipHundredsDigit:
	DEC <PrintDecimalTensCheck
	PLA
	LDX #$FF
PBDMD_TensLoop:
	; Calculate the hundreds digit in decimal.
	INX
	SEC
	SBC #10
	BCS PBDMD_TensLoop
	; we underflowed. add 10 back.
	ADC #10
	PHA
	TXA
	; if both this value and PrintDecimalTensCheck are zero, don't print a zero here. Otherwise, the hundreds digit was printed, and we need to print a zero here.
	ORA <PrintDecimalTensCheck
	BEQ PBDMD_SkipTensDigit
	TXA
	LDX <HighlightTextPrinted
	BEQ PBDMD_SkipHighlightTens
	ORA #$80
PBDMD_SkipHighlightTens:
	STA $2007
PBDMD_SkipTensDigit:
	PLA
	LDX <HighlightTextPrinted
	BEQ PBDMD_SkipHighlightOnes
	ORA #$80
PBDMD_SkipHighlightOnes:
	STA $2007
	PLA
	RTS
;;;;;;;

SetUpNMIRoutineForMainMenu:	; This sets up the values at $700 in RAM to be a JMP to the main menu's NMI routine. (The NMI points to address $700)
	LDA #$4C
	STA $700
	LDA #Low(NMI_Routine)
	STA $701
	LDA #High(NMI_Routine)
	STA $702
	RTS
;;;;;;;

DMASync_50CyclesRemaining:	; Sync the CPU and the DMA, such that the DMA runs exactly 50 CPU cycles after the RTS instruction ends.
	JSR DMASync
	; the DMA is in 406 cycles;
	JSR ClockslideFromWord
	.word 350
	RTS ; 56 -> 50 cycles after this RTS, a DMA will occur.
	
DMASync_50MinusACyclesRemaining: ; Sync the CPU and the DMA, such that the DMA runs exactly 50-A CPU cycles after the RTS instruction ends.
	JSR DMASync
	; the DMA is in 400 cycles;
	JSR ClockslideFromWord
	.word 311
	LDA <Test_UnOp_CycleDelayPostDMA ; 95 -> 92
	JSR Clockslide37_Plus_A	; 92 -> (56-A)
	RTS ; (56-A) -> (50-A) cycles after this RTS, a DMA will occur.
;;;;;;;

	; A giant list of ClockSlides!
	; "What's a clockslide?"
	; It's just a subroutine that wastes a precise amount of CPU cycles.
	; If you want to waste exactly n cycles, run JSR Clockslide_n
	; (Clockslide_14 through Clockslide_50 are defined, and most larger clockslides are a combination of JSRs to those clockslides)

Clockslide_100Minus12: ; This is very handy for the following clockslides I want to make. 100, 200, etc.
	JSR Clockslide_26 ;=32
	JSR Clockslide_50 ;=80
	RTS			      ;=100-12. Remember, JSR and RTS add 12 cycles, so to make clockslide 100, I just need to JSR somewhere with JSR Clockslide_100Minus12
;;;;;;;

Clockslide_50000:
	JSR Clockslide_10000
Clockslide_40000:
	JSR Clockslide_10000
Clockslide_30000:
	JSR Clockslide_10000
Clockslide_20000:
	JSR Clockslide_10000
Clockslide_10000:
	JSR Clockslide_1000
Clockslide_9000:
	JSR Clockslide_1000
Clockslide_8000:
	JSR Clockslide_1000
Clockslide_7000:
	JSR Clockslide_1000
Clockslide_6000:
	JSR Clockslide_1000
Clockslide_5000:
	JSR Clockslide_1000
Clockslide_4000:
	JSR Clockslide_1000
Clockslide_3000:
	JSR Clockslide_1000
Clockslide_2000:
	JSR Clockslide_1000
Clockslide_1000:
	JSR Clockslide_100
Clockslide_900:
	JSR Clockslide_100
Clockslide_800:
	JSR Clockslide_100
Clockslide_700:
	JSR Clockslide_100
Clockslide_600:
	JSR Clockslide_100
Clockslide_500:
	JSR Clockslide_100
Clockslide_400:
	JSR Clockslide_100
Clockslide_300:
	JSR Clockslide_100
Clockslide_200:
	JSR Clockslide_100
Clockslide_100:      
	JSR Clockslide_100Minus12 ; Since JSR and RTS take 12 cycles, let's stall for exactly 100-12 cycles.
	RTS
;;;;;;;

;A frame has about 29780 cycles, so let's make a few around that number.
; I use these clockslides enough that it actually saves bytes to do this.
; NOTE: Don't optimize these using ClockslideFromWord.
; Some tests rely on an interrupt occurring during the clockslide and changing some registers,
; while ClockslideFromWord restores the registers at the end.
Clockslide_29750:
	JSR Clockslide_100Minus12
	JSR Clockslide_50	;150
	JSR Clockslide_600	;750
	JSR Clockslide_9000 ;9750
	JSR Clockslide_20000;29750
	RTS
;;;;;;;
Clockslide_29780:
	JSR Clockslide_29750; 29762
	JSR Clockslide_18   ; 29780
	RTS
;;;;;;;

Clockslide_4320:
	JSR ClockslideFromWord
	.word 4320-12
	RTS
;;;;;;;

Clockslide37_Plus_A:;+6
	STA <$00	; +3
	LDA #$FF	; +2
	STA <$01	; +3
	LDA #36		; +2
	SEC			; +2
	SBC <$00	; +3
	STA <$00	; +3
	JMP [$0000]	; 5 + A + 6
;;;;;;;;;;;;;;;;;

Clockslide64_Minus_A:;+6
	STA <$00	; +3
	LDA #$FF	; +2
	STA <$01	; +3
	JMP [$0000]	; +50 - A
;;;;;;;;;;;;;;;;;

WaitForVBLSpriteZeroHit:
	JSR WaitForVBlank          ; Wait for vblank
	LDA $2002                  ; Read PPUSTATUS
	AND #$40                   ; Mask away everything except the sprite zero hit flag.
	RTS                        ; RTS, and run a BEQ or BNE afterwards.
;;;;;;;

VerifySpriteZeroHits:          ; Verify that sprite zero hits work in this emulator, and don't provide false-positives just because sprite zero is on this scanline, and parts of sprite zero overlap visible pixels.
	                           ; STEP ONE: Intentionally miss a sprite zero hit.
	JSR DisableRendering       ; Disable rendering so the following can happen even out of vblank.
	JSR ClearNametable2_With24 ; Clear nametable 2 with tile $24 (empty tiles)
	JSR ClearPage2             ; Clear Page 2 with all $FFs
	JSR SetUpSpriteZero        ; Prepare sprite zero with the following values:
	.byte $00, $C0, $03, $03   ; Single dot on scanline 4, X = 08
	JSR PrintCHR               ; Update nametable
	.word $2C00                ; And 8x8 box with a single pixel hole in it. (we're intentionally missing this sprite zero hit.)
	.byte $E1, $FF             ; This will trigger the sprite zero hit.
	JSR OAMDMAWithPage2        ; OAM DMA with page 2
	JSR WaitForVBlank          ; Wait for vblank
	JSR EnableRendering        ; Draw both the background and sprites.	
	JSR WaitForVBLSpriteZeroHit; Wait for vblank and load A with $2002.6
	BNE VerifySpriteZeroHits_F ; Fail the test if the sprite zero hit occurred.
	JSR PrintCHR               ; Update nametable
	.word $2C00                ; Single dot to overlap the sprite. (we're intentionally hitting this one)
	.byte $E2, $FF             ; This will trigger the sprite zero hit.	
	JSR OAMDMAWithPage2        ; OAM DMA with page 2
	JSR WaitForVBlank          ; Wait for vblank
	JSR EnableRendering        ; Draw both the background and sprites.	
	JSR WaitForVBLSpriteZeroHit; Wait for vblank and load A with $2002.6
	RTS                        ; and return.
;;;;;;;
VerifySpriteZeroHits_F:
	LDA #0
	RTS
;;;;;;;

FAIL_MisalignedOAMDMA:
	JMP TEST_Fail

TEST_MisalignedOAMDMA_OAM:
	.byte $07, $C0, $00, $80 

TEST_MisalignedOAMDMA:
	;;; Test 1 [Misaligned OAM DMA]: Verify sprite zero hits before running the actual test. ;;;
	JSR VerifySpriteZeroHits ; Use this subroutine to verify if sprite zero hits are working.
	BEQ FAIL_MisalignedOAMDMA; And if they aren't, fail the test.
	INC <ErrorCode
	
	;;; Test 2 [Misaligned OAM DMA]: If the primary OAM Address is non-zero when the OAM DMA occurs, then the data is offset. ;;;
	; This is an easy one.
	; Basically, if the OAM Address is non-zero when the OAM DMA occurs, then the DMA will begin at a non-zero address of OAM and loop around at some point.
	; In this test, I set the OAM Address to $80, and the data at address $280 will end up in sprite zero.

	JSR PrintCHR
	.word $2C30
	.byte $C0, $FF

	JSR ClearPage2
	LDX #3
TEST_MisalignedOAMDMA_Loop:
	LDA TEST_MisalignedOAMDMA_OAM, X
	STA $280, X
	DEX
	BPL TEST_MisalignedOAMDMA_Loop
	
	JSR ResetScroll_2C00
	JSR WaitForVBlank
	LDA #$80 
	STA $2003 ; OAM Address = $80
	
	JSR OAMDMAWithPage2 ; OAM DMA, starting at address $200, but writing to address $80 of OAM, ending at address $7F.
	
	LDA #$FF  ;
	STA $2003 ; 
	STA $2004 ; Return the OAM Address back to zero without OAM corruption.
	
	JSR Clockslide_29780
	
	LDA $2002
	AND #$40
	BEQ FAIL_MisalignedOAMDMA
	
	LDA #1
	RTS
;;;;;;;

;;; SetBRKRoutineFromWord ;;;
; Updates the operands of the JMP instruction at address $600 to be the provided .word
SetBRKRoutineFromWord:           ;
	JSR CopyReturnAddressToByte0 ; Copy the return address into a pointer at address $0000.
	LDY #0                       ;
	LDA [$0000],Y                ; Read the low byte.
	STA $601                     ; Write the low byte to $601.
	INY                          ;
	LDA [$0000],Y                ; Read the high byte.
	STA $602                     ; Write the high byte to $602.
	INY                          ;
	JSR FixRTS                   ; Fix the return address so we skip the .word
	LDA #$4C                     ;
	STA $600                     ; Put a JMP opcode at address $600.
	RTS                          ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	.org $FD00
;;;;;;;;;;;;;;;;;;;;; The clockslide here must be page-aligned.
CSTable:            ; This is a clockslide.
    .byte $C9       ; Jumping to this byte here will take 17 cycles to reach that JMP CSTableSync.
    .byte $C9       ; Jumping to this byte here will take 16 cycles to reach that JMP CSTableSync.
    .byte $C9       ; And jumping here will take 15 cycles, and so on.
    .byte $C9       ; The purpose is to create a way to stall for a precise number of cycles.
    .byte $C9       ; I use this to stall for exactly 0 to 15 cycles (plus 2) depending on...
    .byte $C9       ; ... the lowest nybble of the .word following a JSR to ClockslideFromWord.
    .byte $C9       ; For instance, if the .word was $1003, then the lowest nybble of 3 would...
    .byte $C9       ; ... result in this routine stalling for 3 more cycles than if the value was $1000.
    .byte $C9       ;
    .byte $C9       ;
    .byte $C9       ;
    .byte $C9       ;
    .byte $C9       ;
    .byte $C9       ; If this is executed, the $C5 is the operand. +2 cycles. (4 cycles until the JMP)
    .byte $C5       ; If this is executed, the $EA is the operand. +3 cycles. (3 cycles until the JMP)
    .byte $EA       ; NOP (no operands) +2 cycles
    JMP CSTableSync ; +3 cycles
                    ;
ClockslideFromWord: ; Delay somewhere between 256 and 65536 CPU cycles.
    STA <$FF        ; I overwrite A, X, and Y during this subroutine
    STY <$FE        ; So I store them here temporarily and read them back at the end of the routine.
    STX <$FD        ;
                    ; I cannot use CopyReturnAddressToByte0 because it can take a variable amount of cycles depending on the return address.
    TSX             ; So I need to spend a few bytes doing this without the subroutine.
                    ; Grab the return address from the stack pointer, copy it to [$0000] and increment the one in the stack by 2.
    CLC             ; CLC for the upcoming ADC
    LDA $101,X      ; Load the return address low byte
    STA <$00        ; Store it in address $0000 for an upcoming LDA (Indirect), Y
    ADC #2          ; The .word after the JSR to ClockslideFromWord takes up 2 bytes, so add 2 to the return address.
    STA $101,X      ; Overwrite the return address low byte
    LDA $102,X      ; Load the return address high byte
    STA <$01        ; Store it in address $0001 for the upcoming LDA (Indirect), Y
    ADC #0          ; Add carry to high byte in case it was set when adding 2 to the low byte.
    STA $102,X      ; And overwrite the return address high byte.
                    ;
    LDA #1          ; starting at the old return address +1, read the two bytes that followed the JSR to ClockslideFromWord.
    SEC             ; set the carry flag for the upcoming SBC. We want to make sure emulators that handle JSR incorrectly can still run this.
    SBC <rtsOff     ; Subtract the value from address $003C that was set from a test around power on.
    TAY             ; Transfer the result to Y. At this point Y should equal 1 on an accurate emulator, and 2+ on an inaccurate one.
    LDA [$0000],Y   ; a JSR to ClockslideFromWord should be followed with a 16 bit .word
    STA <$20        ; We just read the low byte of this .word, and store it at address $20.
    INY             ; Increment Y
    LDA [$0000],Y   ; And read the high byte of this .word
    STA <$21        ; Store it at address $21.
                    ; This .word we just read will be the number of CPU cycles to spend inside this subroutine.
	LDA <$00        ; Since LDA (indirect), Y can take an extra cycle if a page boundary is crossed...
	CMP #$FF        ; we need to account for that.
	BNE CSWaste1Cy  ; Branches take 2 or 3 cycles depending on if it was taken or not.
CSWaste1Cy:         ; If we took 2 extra cycles from the LDA (indirect), Y's let's fall behind two cycles.
	BNE CSWaste1Cy2 ; Waste a second cycle.
CSWaste1Cy2:        ; ^
	CMP #$FE        ; And if we need to lose only a single cycle, do it again, but once.
	BNE CSWasteOnly1; ^
CSWasteOnly1:       ;
                    ; First deal with the lowest nybble.
    LDA <$20        ; Load the Low Byte from the .word
    AND #$0F        ; Mask away the upper nybble.
    EOR #$0F        ; Flip the bits in the lower nybble
    STA <$00        ; And store this to $0000 for the upcoming JMP (indirect)
    LDA #HIGH(CSTable) ; Load the high byte for the upcoming JMP (indirect)
    STA <$01        ; And store it to $0001.
    JMP [$0000]     ; Jump to CSTable_xF through CSTable_x0 in order to waste precisely the lowest nybble from .word worth of CPU cycles.
CSTableSync:        ; The clockslide there jumps here:
                    ; Now we've wasted precisely the low nybble + some overhead. We'll resolve the overhead later.
                    ; Now we take care of nybble 1.
    LDA <$20        ; Load the low byte
    LSR A           ; And shift it over four times.
    LSR A           ;
    LSR A           ;
    LSR A           ;
    TAX             ; We're going to run a loop that wastes 16 * X CPU cycles.
    JMP CSXMid      ; Jump to the middle of the loop in case X = 0.
CSXLoop:            ;
    PHP             ; +3 (this saves bytes over using LDA <$00 to spend an odd number of cycles.)
    PLP             ; +4
    NOP             ; +2
    NOP             ; +2
CSXMid:             ;
    DEX             ; +2
    BPL CSXLoop     ; +3
                    ; = 16*X + some overhead which we will resolve later.
                    ; Now wasting the high byte of the .word worth of CPU cycles is a bit tricky.
                    ; It's worth noting that (due to all the overhead with this subroutine) there is a minimum of 256 CPU cycles we can waste here.
    LDX <$21        ; X = the high byte of the .word
    JMP CSZYLoop_Mid; Just like with nybble 1, we skip ahead in case X=0.
CSZYLoop:           ; Writing a loop to waste 249 cycles makes this routine easier to copy/paste into other projects, rather than needing an existing clockslide.
    LDY #49         ; Waste exactly 249 cycles by running this loop 26 times.
CSWaste249Cy:       ; This loop (plus the LDY #49, and following LDA <$0) takes 249 cycles.
    DEY             ; With the DEX, NOP, and BNE back into this loop, the whole thing takes 256 cycles per iteration.
    BNE CSWaste249Cy;
    LDA <$00        ;
CSZYLoop_Mid:       ;
    DEX             ; Decrement X
    NOP             ; If X is not equal to zero...
    BNE CSZYLoop    ; keep running this loop.
                    ;
                    ; Since we ran that "waste 256 cycles" loop 1 less than the .word would suggest, we would have 256 cycles missing!
                    ; That's where the overhead comes in. We actually only have 94 cycles to make up.
                    ; This can easily be wasted with another loop.
    LDX #18         ; We're pretty much just going to run a loop decrementing X until X hits zero.
CSWaste94Cy:        ;
    DEX             ; X--
    BNE CSWaste94Cy ; Loop until X = 0.
	LDA <$00        ;
    LDX <$FD        ; Now the remaining instructions restore the A, X, and Y registers.
    LDY <$FE        ; ^
    LDA <$FF        ; ^
    RTS             ; We're done here.
;;;;;;;;;;;;;;;;;;;;;

AsciiToCHR:; This table converts the ASCII values stored in the ROM to the indexes into the pattern table I made. 
	; (I omit the first 32 byte values, so when reading from this table you want to offset this by -32)
	.byte $24, $26, $24, $24, $35, $24, $24, $24, $24, $24, $32, $30, $29, $31, $25, $33
	.byte $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $28, $24, $24, $34, $24, $27
	.byte $24, $0A, $0B, $0C, $0D, $0E, $0F, $10, $11, $12, $13, $14, $15, $16, $17, $18
	.byte $19, $1A, $1B, $1C, $1D, $1E, $1F, $20, $21, $22, $23, $24, $24, $24, $24, $24
	.byte $24, $0A, $0B, $0C, $0D, $0E, $0F, $10, $11, $12, $13, $14, $15, $16, $17, $18
	.byte $19, $1A, $1B, $1C, $1D, $1E, $1F, $20, $21, $22, $23;, $24, $24, $24, $24, $24

	.org $FDF3
TEST_IFlagLatency_PageBoundaryTest:
	;;; Test B [Interrupt Flag Latency]: Do branches poll for interrupts before cycle 4? (They should) ;;;
	JSR TEST_IFlagLatency_StartTest_10ExtraCycles ; clear address $50, and sync with DMA. X=0. We have 12 cycles until the DMA instead of the usual 2 these tests have used.
	LDA #$5A ; +2 (10 cycles until DMA)
	STA <$50 ; +3 (7 cycles until DMA)
	LDA <ErrorCode ; +3 cycles (4 cycles until DMA). This is also using a known non-zero-value, so this branch WILL be taken.
	CLI		 ; +2 cycles (2 cycles until DMA)
	BNE TEST_IFlagLatency_Branch3 ; [1: read opcode] (poll for interrupts, no interrupts) [2: read operand] [DMC DMA, set IRQ Level detector low] [3: move the PC] (Poll for interrupts, we got one!) [4: update PC high]
	NOP	; The PC will be here at address $FEFF while taking the branch.
	; Address $FE00:
	.byte $40 ; This is the DPCM sample used for the APU Register Activation test.

	; Address $FE01:
TEST_IFlagLatency_Branch3:
	; IRQ should happen here.
	INX
	LDA <$50
	BNE FAIL_IFlagLatencyC
	INC <ErrorCode
	JMP TEST_IFlagLatency_Test_C
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

FAIL_IFlagLatencyC:
	SEI
	JMP TEST_Fail
;;;;;;;;;;;;;;;;;
	; Address $FE0F:
New_VBL_Sync:
	; This subroutine syncs to scanline 241, dot 0.
	JSR DisableRendering
	LDA $2002
New_VBL_Sync_Loop1:
	LDA $2002
	BMI New_VBL_Sync_Loop1
	JSR ClockslideFromWord
	.word 29721
New_VBL_Sync_Loop2:
	JSR ClockslideFromWord
	.word 29774
	LDA $2002				; +4
	BPL New_VBL_Sync_Loop2	; +3 = 29781
	JSR ClockslideFromWord
	.word 59552
	RTS
;;;;;;;

	.org $FE49	

		
DMASyncWithoutOpenBus:
	; This function *should* exit with exactly 406 CPU cycles until the DMA occurs.
	; It's a very slightly modified version of the DMA sync routine made by blargg in 2005. (This version has an exit condition in case the DMA timing is so off that it would loop forever.)
	; It doesn't rely on reading open bus, rather ii just simply relies on perfectly timed DMAs, and the 2 or 3 cpu cycle delay after writing to $4015.
	; It's worth noting that function *is* consistent on hardware, and it does work. However, despite this, a lot of emulators have incorrect timing for reads from $4015, and won't actually be in sync after this runs.
	; Hence the existence of the open bus DMA Sync routine, but wouldn't you know it- even fewer emulators implement the DMC DMA updating the data bus, so... not much I can do about that.
	STX <$0E ; I can't use Copy_X because it's used by ClockslideFromWord
	STY <$0F ; I can't use Copy_Y because it's used by ClockslideFromWord
	LDX #0
	LDA #$FF
	STA $4012 ; Sample address $FFC0.
    LDA #$80	; Slowest Speed
	SEI
    STA $4010	; Also enable the DMC IRQ
    LDA #0
    STA $4013	; Length = 0 (+1)
    LDA $4015	; Disable DMC
      
	LDA #$10
    STA $4015 ; Enable DMC (clear the DMC buffer)
	NOP
	STA $4015 ; Enable DMC a second time.
    ; verify the emulator will not infinitely loop during the coarse sync.
	JSR Clockslide_10000 ; Wait 10000 CPU cycles to verify the DMC DMA stops playing on its own.
	BIT $4015
	BNE sync_dmc_fail ; If it's still playing, abort!
	  
    LDA #$10
    STA $4015 ; Enable DMC (clear the DMC buffer)
	NOP
	STA $4015 ; Enable DMC a second time.
    ; Coarse synchronize
dma_sync_loop1:
    BIT $4015	; This only exits once bit 4 is cleared.
    BNE dma_sync_loop1
    NOP      
    ; Fine synchronize. 3421+4 clocks per iteration
    NOP               ; 2
    NOP               ; 2
    LDA #226          ; 3391 delay
    BNE dma_sync_first; 3
dma_sync_wait:
    LDA #226          ; 3406 delay
	; 15 extra CPU cycles.
	INX
	BEQ sync_dmc_fail
	CMP <$00
	NOP
	NOP
	NOP
	NOP
dma_sync_first:
    NOP
    NOP
    NOP
    NOP
    SEC
    SBC #1
    BNE dma_sync_first
                     ; 4 DMC wait-states
    LDA #$10         ; 2
    STA $4015        ; 4
    NOP              ; 2
    BIT $4015        ; 4
    BNE dma_sync_wait; 3
    ; The DMA is now synced!

	LDA #$0F
	STA $4010 ; disable the DMC IRQ, set the speed to the fastest.
	JSR ClockslideFromWord
	.word 3380
	NOP
	LDA #$10
    STA $4015
	LDA #$10
    STA $4015
	NOP
sync_dmc_fail:
	LDX <$0E
	LDY <$0F
	RTS				  ; 412 -> 406
	; the next DMA is at (432) cycles, so we have 406 cycles to go.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; VerifyReturnAddressesAreCorrect;;;
; Verify the JSR instruction is pushing the correct value for the return address.
VerifyReturnAddressesAreCorrect:
	TSX         ; Transfer the stack pointer to X
	INX         ; Increment X, so now we can read from $100, X to get the low byte of the return address.
	LDA $100, X ; $02 is the correct value to read here. A value of $03 is wrong. $04 is right out.
	SEC         ; Anyway, subtract by 2.
	SBC #02     ; The resulting value is how wrong the emulator's return address is.
	STA <rtsOff ; Record this. A lot of subroutines need to read arguments from the return address, so we need to make sure we read from the right place.
	RTS         ;
;;;;;;;;;;;;;;;;;

VblSync_Plus_A: ; In this context, the value of A will translate to 1 additional PPU cycle. (by stalling for 29781*A CPU cycles)
	PHA
	LDA <result_VblankSync_PreTest		; Check if this sync routine will loop infinitely.
	BMI VblSync_ABORT	; If it will, just RTS without syncing. It was going to fail the test anyway with frame timing that incorrect.
	JSR WaitForVBlank
	JSR New_VBL_Sync	; Sync to VBlank dot 0
	PLA
VblSync_Plus_A_Loop:   
	JSR ClockslideFromWord
	.word 29774
	CLC						; + 2
	ADC #$FF 				; + 2
	BCS VblSync_Plus_A_Loop ; + 3 if looping, 2 otherwise. (29781 CPU cycles if looping. Each frame is 29780.67 CPU cycles long, so this advances 1 PPU cycle)
	JSR ClockslideFromWord
	.word 59548
	JSR ClockslideFromWord
	.word 29781
	BIT $2002
	RTS
	
	VblSync_ABORT:	; This emulator failed the pre-test, implying that this will loop infinitely, so instead of doing that, just don't bother.
	PLA
	RTS
;;;;;;;

	.org $FF00
Clockslide:
	; JSR takes 6 cycles.
	; The following bytes are labeled with the total cycles until the RTS instruction ends.
	; Clockslide has a minimum of 12 cycles.
	; EXAMPLE USE: Let's count CPU cycles!
	; LDA #00            ; +2 cycles
	; STA $0100          ; +4 cycles
	; JSR Clockslide_45  ; +45 cycles
	; LDA $2002			 ; +3 cycles
	
Clockslide_50:
	.byte $C9	; If you start executing here, there are 38 cycles between here and the RTS instruction. (+6 for the JSR, +6 for the RTS = 50)
Clockslide_49:
	.byte $C9	; If you start executing here, there are 37 cycles between here and the RTS instruction. (+6 for the JSR, +6 for the RTS = 49)
Clockslide_48:
	.byte $C9	; If you start executing here, there are 36 cycles between here and the RTS instruction. (+6 for the JSR, +6 for the RTS = 48)
Clockslide_47:
	.byte $C9	; ... and so on.
Clockslide_46:
	.byte $C9	; In case you're wondering how this works...
Clockslide_45:
	.byte $C9	; opcode $C9 is for "CMP Immediate". (Which unfortunately updates the CPU status flags...)
Clockslide_44:
	.byte $C9	; CMP Immediate takes 2 cycles, and is also 2 bytes long. (Opcode and Operand)
Clockslide_43:
	.byte $C9	; ...
Clockslide_42:
	.byte $C9
Clockslide_41:
	.byte $C9
Clockslide_40:
	.byte $C9
Clockslide_39:
	.byte $C9
Clockslide_38:
	.byte $C9
Clockslide_37:
	.byte $C9
Clockslide_36:
	.byte $C9
Clockslide_35:
	.byte $C9
Clockslide_34:
	.byte $C9
Clockslide_33:
	.byte $C9
Clockslide_32:
	.byte $C9
Clockslide_31:
	.byte $C9
Clockslide_30:
	.byte $C9
Clockslide_29:
	.byte $C9
Clockslide_28:
	.byte $C9
Clockslide_27:
	.byte $C9
Clockslide_26:
	.byte $C9
Clockslide_25:
	.byte $C9
Clockslide_24:
	.byte $C9
Clockslide_23:
	.byte $C9
Clockslide_22:
	.byte $C9
Clockslide_21:
	.byte $C9
Clockslide_20:
	.byte $C9
Clockslide_19:
	.byte $C9
Clockslide_18:
	.byte $C9
Clockslide_17:
	.byte $C9
Clockslide_16:
	.byte $C9	; If this is executed, the $C5 is the operand. +2 cycles.
Clockslide_15:
	.byte $C5	; CMP <ZeroPage (takes 3 cycles). If this is executed, the $EA is the operand.
Clockslide_14:
	.byte $EA	; NOP (no operands)
Clockslide_12:
	.byte $60	; RTS (+6 cycles)
;;;;;;;;;;;;;

DMASync: ; Line up the CPU and the DMA. The DMA occurs 406 CPU cycles after the RTS. (typically, this leads into a few clockslides, and another RTS)
	LDA <result_DMCDMASync_PreTest ; Check if we need to run the "does the DMA update the data bus" test.
	BEQ TEST_DoesTheDMAUpdateOpenBus ; if we haven't ran this yet, run this test, then return back here.
	CMP #01
	BEQ DMASync_TheGoodOne
	JMP DMASyncWithoutOpenBus
DMASync_TheGoodOne:
	; This function very reliably exits with exactly 406 CPU cycles until the DMA occurs.
	; However, it relies on open bus behavior, with the consequence of an infinite loop if not correctly emulated.
	STA <Copy_A
	LDA #$4F ; loop, max speed.
	STA $4010
	LDA #0
	STA $4011 ; minimum value of DMC
	LDA #$FF
	STA $4012 ; Sample address $FFC0.
	LDA #0
	STA $4013 ; #1 * 0 + 1 = 1 byte length. (IT MUST BE A 1-BYTE LONG SAMPLE! Some tests rely on the address counter being reset when the DMA occurs.)
	LDA #$10
	STA $4015 ; Start the DMC DMA loop
	NOP
	NOP
DMASync_Loop:
	LDA $4000 ; Open bus! Either we will read $40 from the high byte, or $00 from the DMA.
	;	[Read AD] [Read 00] [Read 40] [DMA PUT (1)] [DMA GET (2)] [DMA PUT (3)] [DMA GET (4)] [Read open bus (5)]
	BNE DMASync_Loop ; If the DMA occurs, LDA $4000 will read $00 ; +2 (7)
	LDA #$0F ; don't loop, continue at max speed. ; +2 (9)
	STA $4010 ; +4 (13)
	LDA <$00  ; +3 (16)
	LDA Copy_A; +4 (20)
	RTS 	  ; +6 (26)
	; the next DMA is at (432) cycles, so we have 406 cycles to go.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	
TEST_DoesTheDMAUpdateOpenBus:
	; let's find out!
	STA <Copy_A
	LDA $4000
	BEQ TEST_DoesTheDMA_Fail
	LDA #$4F ; loop, max speed.
	STA $4010
	LDA #0
	STA $4011 ; minimum value of DMC
	LDA #$FF
	STA $4012 ; Sample address $FFC0.
	LDA #0
	STA $4013 ; #1 byte length. (I still have 17 00s in a row since other tests do use a length of 17)
	LDA #$10
	STA $4015 ; Start the DMC DMA loop
	LDX #0
	LDY #0
TEST_DoesTheDMA_Loop:
	DEX
	BNE TEST_DoesTheDMA_LoopPostDec
	DEY
	BEQ TEST_DoesTheDMA_Fail
TEST_DoesTheDMA_LoopPostDec:
	LDA $4000
	BNE TEST_DoesTheDMA_Loop
	LDA $4000
	BEQ TEST_DoesTheDMA_Fail
	LDA #01
	STA <result_DMCDMASync_PreTest
	JMP DMASync
TEST_DoesTheDMA_Fail:
	LDA #02
	STA <result_DMCDMASync_PreTest
	JMP DMASync
;;;;;;;;;;;;;;;	

	.org $FFC0
	; 33 00s. This will be the DPCM "audio sample" played during the DMC DMA Sync loop. It should just be silence.
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	.byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	
	OAMDMAWithPage2:
	LDA #2
	STA $4014
	RTS
;;;;;;;
	
	.org $FFF5
TEST_AddrMode_Relative_FFF5:
	; This is part of test 2 of TEST_AddrMode_Relative
	; A = 0, so this branch to $0050 is always taken.
	LDA #0
	.byte $F0, $57; BEQ to address $0050
	; Address $0050 contains bytes that will branch back here to this RTS.
	RTS
;;;;;;;
	.org $FFFA	; Interrupt vectors go here:
	.word $0700 ; NMI
	.word RESET ; Reset
	.word $0600 ; IRQ

	;;;; NESASM COMPILER STUFF, ADDING THE PATTERN DATA ;;;;

	.incchr "Sprites.pcx"
	.incchr "Tiles.pcx"