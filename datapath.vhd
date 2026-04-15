--================ datapath.vhd =================================
-- ELE344 Conception et architecture de processeurs
-- Hiver 2026, Ecole de technologie superieure
-- ***** Milette André et Thomas Foo ************
-- ***** MILA73360201 FOOT20289801 ************
-- =============================================================
-- Description: 
--              Architecture Datapath
-- =============================================================
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY datapath IS
    PORT (
        Clk                : IN  std_logic;
        Reset              : IN  std_logic;
        MemtoReg           : IN  std_logic;
        Branch             : IN  std_logic;
        AluSrc             : IN  std_logic;
        RegDst             : IN  std_logic;
        RegWrite           : IN  std_logic;
        Jump               : IN  std_logic;
        MemReadIn          : IN  std_logic;
        MemWriteIn         : IN  std_logic;
        AluControl         : IN  std_logic_vector(3 downto 0);
        Instruction        : IN  std_logic_vector(31 downto 0);
        
        -- NOUVEAU PORT : Sortie de l'instruction du registre IF/ID vers le contrôleur
        Instruction_ID_Out : OUT std_logic_vector(31 downto 0);
        
        ReadData           : IN  std_logic_vector(31 downto 0);
        MemReadOut         : OUT std_logic;
        MemWriteOut        : OUT std_logic;
        PC                 : OUT std_logic_vector(31 downto 0);
        AluResult          : OUT std_logic_vector(31 downto 0);
        WriteData          : OUT std_logic_vector(31 downto 0)
    );
END datapath;

ARCHITECTURE cheminDonnee OF datapath IS

    SIGNAL IF_PCNextBr          : std_logic_vector(31 DOWNTO 0);
    SIGNAL IF_PCNext            : std_logic_vector(31 DOWNTO 0);
    SIGNAL IF_PC                : std_logic_vector(31 DOWNTO 0);
    SIGNAL IF_PCPlus4           : std_logic_vector(31 DOWNTO 0);
    SIGNAL IF_ID_PCPlus4        : std_logic_vector(31 DOWNTO 0);
    SIGNAL IF_ID_Instruction    : std_logic_vector(31 DOWNTO 0);
    SIGNAL ID_PCJump            : std_logic_vector(31 DOWNTO 0);
    SIGNAL ID_SignImm           : std_logic_vector(31 DOWNTO 0);
    SIGNAL ID_rs                : std_logic_vector(4 DOWNTO 0);
    SIGNAL ID_rt                : std_logic_vector(4 DOWNTO 0);
    SIGNAL ID_rd                : std_logic_vector(4 DOWNTO 0);
    SIGNAL ID_rd1               : std_logic_vector(31 DOWNTO 0);
    SIGNAL ID_rd2               : std_logic_vector(31 DOWNTO 0);
    SIGNAL ID_Jump              : std_logic;
    SIGNAL ID_MemtoReg          : std_logic;
    SIGNAL ID_MemWrite          : std_logic;
    SIGNAL ID_MemRead           : std_logic;
    SIGNAL ID_Branch            : std_logic;
    SIGNAL ID_AluSrc            : std_logic;
    SIGNAL ID_RegDst            : std_logic;
    SIGNAL ID_RegWrite          : std_logic;
    SIGNAL ID_AluControl        : std_logic_vector(3 DOWNTO 0);
    SIGNAL EX_PCBranch          : std_logic_vector(31 DOWNTO 0);
    SIGNAL EX_PCSrc             : std_logic;
    SIGNAL EX_SignImmSh         : std_logic_vector(31 DOWNTO 0);
    SIGNAL EX_ForwardA          : std_logic_vector(1 DOWNTO 0);
    SIGNAL EX_ForwardB          : std_logic_vector(1 DOWNTO 0);
    SIGNAL EX_preSrcB           : std_logic_vector(31 DOWNTO 0);
    SIGNAL EX_SrcB              : std_logic_vector(31 DOWNTO 0);
    SIGNAL EX_SrcA              : std_logic_vector(31 DOWNTO 0);
    SIGNAL EX_AluResult         : std_logic_vector(31 DOWNTO 0);
    SIGNAL EX_Zero              : std_logic;
    SIGNAL ID_EX_AluSrc         : std_logic;
    SIGNAL ID_EX_RegDst         : std_logic;
    SIGNAL ID_EX_AluControl     : std_logic_vector(3 DOWNTO 0);
    SIGNAL EX_WriteReg          : std_logic_vector(4 DOWNTO 0);
    SIGNAL ID_EX_rt             : std_logic_vector(4 DOWNTO 0);
    SIGNAL ID_EX_rs             : std_logic_vector(4 DOWNTO 0);
    SIGNAL ID_EX_rd1            : std_logic_vector(31 DOWNTO 0);
    SIGNAL ID_EX_Branch         : std_logic;
    SIGNAL EX_cout              : std_logic;
    SIGNAL ID_EX_MemWrite       : std_logic;
    SIGNAL ID_EX_MemRead        : std_logic;
    SIGNAL ID_EX_RegWrite       : std_logic;
    SIGNAL ID_EX_MemtoReg       : std_logic;
    SIGNAL ID_EX_SignImm        : std_logic_vector(31 DOWNTO 0);
    SIGNAL ID_EX_rd             : std_logic_vector(4 DOWNTO 0);
    SIGNAL ID_EX_rd2            : std_logic_vector(31 DOWNTO 0);
    SIGNAL ID_EX_PCPlus4        : std_logic_vector(31 DOWNTO 0);
    SIGNAL ID_EX_instruction    : std_logic_vector(31 DOWNTO 0);
    SIGNAL EX_MEM_AluResult     : std_logic_vector(31 DOWNTO 0);
    SIGNAL EX_MEM_MemWrite      : std_logic;
    SIGNAL EX_MEM_MemRead       : std_logic;
    SIGNAL EX_MEM_MemtoReg      : std_logic;
    SIGNAL EX_MEM_RegWrite      : std_logic;
    SIGNAL EX_MEM_preSrcB       : std_logic_vector(31 DOWNTO 0);
    SIGNAL EX_MEM_WriteReg      : std_logic_vector(4 DOWNTO 0);
    SIGNAL EX_MEM_instruction   : std_logic_vector(31 DOWNTO 0);
    SIGNAL WB_Result            : std_logic_vector(31 DOWNTO 0);
    SIGNAL MEM_WB_WriteReg      : std_logic_vector(4 DOWNTO 0);
    SIGNAL MEM_WB_MemtoReg      : std_logic;
    SIGNAL MEM_WB_RegWrite      : std_logic;
    SIGNAL MEM_WB_AluResult     : std_logic_vector(31 DOWNTO 0);
    SIGNAL MEM_WB_readdata      : std_logic_vector(31 DOWNTO 0);
    SIGNAL MEM_WB_instruction   : std_logic_vector(31 DOWNTO 0);

BEGIN

    -- ============================================================
    -- Sorties mémoire
    -- ============================================================
    MemReadOut  <= EX_MEM_MemRead;
    MemWriteOut <= EX_MEM_MemWrite;

    -- ============================================================
    -- IF : Instruction Fetch
    -- ============================================================

    IF_PCPlus4 <= std_logic_vector(unsigned(IF_PC) + 4);

    -- Adresse Jump : PCPlus4[31-28] & Instruction[25-0] & "00"  (signal 54)
    -- Utilise IF_ID_Instruction car le jump est décodé en ID
    ID_PCJump <= IF_ID_PCPlus4(31 downto 28) & IF_ID_Instruction(25 downto 0) & "00";

    -- Mux PCSrc : PC+4 ou branchement (décision vient de EX)
    IF_PCNextBr <= EX_PCBranch when EX_PCSrc = '1' else IF_PCPlus4;

    -- Mux Jump : résultat précédent ou adresse jump (signal 7)
    IF_PCNext <= ID_PCJump when ID_Jump = '1' else IF_PCNextBr;

    -- Registre PC
    PC_Proc : PROCESS(Clk, Reset)
    BEGIN
        IF Reset = '1' THEN
            IF_PC <= (others => '0');
        ELSIF rising_edge(Clk) THEN
            IF_PC <= IF_PCNext;
        END IF;
    END PROCESS;

    PC <= IF_PC;

    -- ============================================================
    -- Registre pipeline IF/ID
    -- ============================================================
    PROCESS(Clk, Reset)
    BEGIN
        IF Reset = '1' THEN
            IF_ID_PCPlus4     <= (others => '0');
            IF_ID_Instruction <= (others => '0');
        ELSIF rising_edge(Clk) THEN
            IF_ID_PCPlus4     <= IF_PCPlus4;
            IF_ID_Instruction <= Instruction;
        END IF;
    END PROCESS;

    -- ============================================================
    -- ID : Instruction Decode
    -- ============================================================

    -- Champs de l'instruction
    ID_rs      <= IF_ID_Instruction(25 downto 21); -- signal 10
    ID_rt      <= IF_ID_Instruction(20 downto 16); -- signal 9
    ID_rd      <= IF_ID_Instruction(15 downto 11); -- signal 8

    -- Extension de signe (signal 11)
    ID_SignImm <= std_logic_vector(resize(signed(IF_ID_Instruction(15 downto 0)), 32));

    -- Signaux de contrôle (viennent des ports — contrôleur externe)
    ID_Branch    <= Branch;
    ID_MemRead   <= MemReadIn;
    ID_MemWrite  <= MemWriteIn;
    ID_MemtoReg  <= MemtoReg;
    ID_AluSrc    <= AluSrc;
    ID_RegDst    <= RegDst;
    ID_RegWrite  <= RegWrite;
    ID_AluControl<= AluControl;

    -- Banc de registres
    u_regfile : ENTITY WORK.RegFile
        PORT MAP (
            clk => Clk,
            we  => MEM_WB_RegWrite,
            ra1 => ID_rs,
            ra2 => ID_rt,
            wa  => MEM_WB_WriteReg,
            wd  => WB_Result,
            rd1 => ID_rd1,
            rd2 => ID_rd2
        );

    -- Signaux de contrôle ID (ajout Jump)
    ID_Jump   <= Jump; -- signal 7, contrôle le mux PC en IF


    -- ============================================================
    -- Registre pipeline ID/EX
    -- ============================================================
    PROCESS(Clk, Reset)
    BEGIN
        IF Reset = '1' THEN
            ID_EX_PCPlus4     <= (others => '0');
            ID_EX_rd1         <= (others => '0');
            ID_EX_rd2         <= (others => '0');
            ID_EX_SignImm     <= (others => '0');
            ID_EX_rs          <= (others => '0');
            ID_EX_rt          <= (others => '0');
            ID_EX_rd          <= (others => '0');
            ID_EX_instruction <= (others => '0');
            ID_EX_Branch      <= '0';
            ID_EX_MemRead     <= '0';
            ID_EX_MemWrite    <= '0';
            ID_EX_MemtoReg    <= '0';
            ID_EX_AluSrc      <= '0';
            ID_EX_RegDst      <= '0';
            ID_EX_RegWrite    <= '0';
            ID_EX_AluControl  <= (others => '0');
        ELSIF rising_edge(Clk) THEN
            ID_EX_PCPlus4     <= IF_ID_PCPlus4;
            ID_EX_rd1         <= ID_rd1;
            ID_EX_rd2         <= ID_rd2;
            ID_EX_SignImm     <= ID_SignImm;
            ID_EX_rs          <= ID_rs;
            ID_EX_rt          <= ID_rt;
            ID_EX_rd          <= ID_rd;
            ID_EX_instruction <= IF_ID_Instruction;
            ID_EX_Branch      <= ID_Branch;
            ID_EX_MemRead     <= ID_MemRead;
            ID_EX_MemWrite    <= ID_MemWrite;
            ID_EX_MemtoReg    <= ID_MemtoReg;
            ID_EX_AluSrc      <= ID_AluSrc;
            ID_EX_RegDst      <= ID_RegDst;
            ID_EX_RegWrite    <= ID_RegWrite;
            ID_EX_AluControl  <= ID_AluControl;
        END IF;
    END PROCESS;

    -- ============================================================
    -- EX : Execute
    -- ============================================================

    -- Shift left 2 + additionneur branchement
    EX_SignImmSh <= ID_EX_SignImm(29 downto 0) & "00";
    EX_PCBranch  <= std_logic_vector(unsigned(ID_EX_PCPlus4) + unsigned(EX_SignImmSh));

    -- PCSrc : branchement pris (signal 18 : AND entre Branch et Zero)
    EX_PCSrc <= ID_EX_Branch AND EX_Zero;

    -- Sélection registre destination rd ou rt
    EX_WriteReg <= ID_EX_rd when ID_EX_RegDst = '1' else ID_EX_rt;

    -- ---- Forwarding Unit (Unité d'envoi) ----------------------
    EX_ForwardA <= "10" when (EX_MEM_RegWrite = '1'
                              and EX_MEM_WriteReg /= "00000"
                              and EX_MEM_WriteReg = ID_EX_rs) else
                   "01" when (MEM_WB_RegWrite  = '1'
                              and MEM_WB_WriteReg  /= "00000"
                              and MEM_WB_WriteReg  = ID_EX_rs) else
                   "00";

    EX_ForwardB <= "10" when (EX_MEM_RegWrite = '1'
                              and EX_MEM_WriteReg /= "00000"
                              and EX_MEM_WriteReg = ID_EX_rt) else
                   "01" when (MEM_WB_RegWrite  = '1'
                              and MEM_WB_WriteReg  /= "00000"
                              and MEM_WB_WriteReg  = ID_EX_rt) else
                   "00";

    -- Mux 3-entrées SrcA
    EX_SrcA <= EX_MEM_AluResult when EX_ForwardA = "10" else
               WB_Result        when EX_ForwardA = "01" else
               ID_EX_rd1;

    -- Mux 3-entrées preSrcB
    EX_preSrcB <= EX_MEM_AluResult when EX_ForwardB = "10" else
                  WB_Result        when EX_ForwardB = "01" else
                  ID_EX_rd2;

    -- Mux AluSrc (signal 25/26) : immédiat ou registre forwardé
    EX_SrcB <= ID_EX_SignImm when ID_EX_AluSrc = '1' else EX_preSrcB;

    -- UAL
    u_ual : ENTITY WORK.UAL
        PORT MAP (
            ualControl => ID_EX_AluControl,
            srcA       => EX_SrcA,
            srcB       => EX_SrcB,
            result     => EX_AluResult,
            cout       => EX_cout,
            zero       => EX_Zero
        );

    -- ============================================================
    -- Registre pipeline EX/MEM
    -- ============================================================
    PROCESS(Clk, Reset)
    BEGIN
        IF Reset = '1' THEN
            EX_MEM_AluResult   <= (others => '0');
            EX_MEM_preSrcB     <= (others => '0');
            EX_MEM_WriteReg    <= (others => '0');
            EX_MEM_instruction <= (others => '0');
            EX_MEM_MemWrite    <= '0';
            EX_MEM_MemRead     <= '0';
            EX_MEM_MemtoReg    <= '0';
            EX_MEM_RegWrite    <= '0';
        ELSIF rising_edge(Clk) THEN
            EX_MEM_AluResult   <= EX_AluResult;
            EX_MEM_preSrcB     <= EX_preSrcB;
            EX_MEM_WriteReg    <= EX_WriteReg;
            EX_MEM_instruction <= ID_EX_instruction;
            EX_MEM_MemWrite    <= ID_EX_MemWrite;
            EX_MEM_MemRead     <= ID_EX_MemRead;
            EX_MEM_MemtoReg    <= ID_EX_MemtoReg;
            EX_MEM_RegWrite    <= ID_EX_RegWrite;
        END IF;
    END PROCESS;

    -- ============================================================
    -- MEM : Memory Access
    -- ============================================================

    -- Sorties vers mémoire de données
    AluResult <= EX_MEM_AluResult;
    WriteData <= EX_MEM_preSrcB;

    -- ============================================================
    -- Registre pipeline MEM/WB
    -- ============================================================
    PROCESS(Clk, Reset)
    BEGIN
        IF Reset = '1' THEN
            MEM_WB_AluResult   <= (others => '0');
            MEM_WB_readdata    <= (others => '0');
            MEM_WB_WriteReg    <= (others => '0');
            MEM_WB_instruction <= (others => '0');
            MEM_WB_MemtoReg    <= '0';
            MEM_WB_RegWrite    <= '0';
        ELSIF rising_edge(Clk) THEN
            MEM_WB_AluResult   <= EX_MEM_AluResult;
            MEM_WB_readdata    <= ReadData;
            MEM_WB_WriteReg    <= EX_MEM_WriteReg;
            MEM_WB_instruction <= EX_MEM_instruction;
            MEM_WB_MemtoReg    <= EX_MEM_MemtoReg;
            MEM_WB_RegWrite    <= EX_MEM_RegWrite;
        END IF;
    END PROCESS;

    -- ============================================================
    -- WB : Write Back
    -- ============================================================
    -- Mux 45 : ReadData ou AluResult
    WB_Result <= MEM_WB_readdata when MEM_WB_MemtoReg = '1' else
                 MEM_WB_AluResult;

    -- ============================================================
    -- NOUVEAU : Transmission de l'instruction au contrôleur (Étage ID)
    -- ============================================================
    Instruction_ID_Out <= IF_ID_Instruction;

END cheminDonnee;