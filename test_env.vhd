library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.all;  

entity test_env is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC_VECTOR(4 downto 0); 
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           an : out STD_LOGIC_VECTOR (7 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0));
end test_env;

architecture Behavioral of test_env is

component MPG is
  Port (en: out std_logic;
        input: in std_logic;
        clk: in std_logic);
end component;

component SSD is
  Port (clk: in std_logic;
        digits: in std_logic_vector(31 downto 0);
        an: out std_logic_vector(7 downto 0);
        cat: out std_logic_vector(6 downto 0));
end component;

component EX is
  Port (
    PCinc        : in  std_logic_vector(31 downto 0);
    RD1          : in  std_logic_vector(31 downto 0);
    RD2          : in  std_logic_vector(31 downto 0);
    Ext_Imm      : in  std_logic_vector(31 downto 0);
    func         : in  std_logic_vector(5 downto 0);
    sa           : in  std_logic_vector(4 downto 0);
    ALUSrc       : in  std_logic;
    ALUOp        : in  std_logic_vector(1 downto 0);
    BranchAdress : out std_logic_vector(31 downto 0);
    ALURes       : out std_logic_vector(31 downto 0);
    Zero         : out std_logic;
    RegDst : in std_logic;
    rd: in std_logic_vector(4 downto 0);
    rt :in std_logic_vector(4 downto 0);
    WA_EX_MEM:out std_logic_vector(4 downto 0)
  );
end component;

component MEM is
  Port (
    clk       : in  std_logic;
    enable    : in  std_logic;
    MemWrite  : in  std_logic;
    ALUResIn  : in  std_logic_vector(31 downto 0);
    RD2       : in  std_logic_vector(31 downto 0);
    ALUResOut : out std_logic_vector(31 downto 0);
    MemData   : out std_logic_vector(31 downto 0)
  );
end component;

component IFetch is
  Port (clk: in std_logic;
        rst: in std_logic;
        en: in std_logic;
        branch_adress: in std_logic_vector(31 downto 0);
        jump_adress: in std_logic_vector(31 downto 0);
        Jump: in std_logic;
        PCsrc: in std_logic;
        instruction: out std_logic_vector(31 downto 0);
        pc_inc: out std_logic_vector(31 downto 0));
end component;

component ID is
  Port (clk: in std_logic;
        en: in std_logic;
        Instr: in std_logic_vector(25 downto 0);
        WD: in std_logic_vector(31 downto 0);
        RegWrite: in std_logic;
        ExtOp: in std_logic;
        RD1: out std_logic_vector(31 downto 0);
        RD2: out std_logic_vector(31 downto 0);
        Ext_Imm: out std_logic_vector(31 downto 0);
        func: out std_logic_vector(5 downto 0);
        sa: out std_logic_vector(4 downto 0);
        rt : out STD_LOGIC_VECTOR (4 downto 0); 
        rd : out STD_LOGIC_VECTOR (4 downto 0);
        WA_MEM:in std_logic_vector(4 downto 0));
end component;

component UC is
  Port (opcode: in std_logic_vector(5 downto 0);
        RegDst: out std_logic;
        ExtOp: out std_logic;
        ALUSrc: out std_logic;
        Branch: out std_logic;
        Jump: out std_logic;
        ALUOp: out std_logic_vector(1 downto 0);
        MemWrite: out std_logic;
        MemtoReg: out std_logic;
        RegWrite: out std_logic;
        BranchType :out  std_logic);
end component; 


-- semnale pipeline ?i de control
  signal Instruction, PCp4, RD1, RD2, WD, Ext_imm : STD_LOGIC_VECTOR(31 downto 0) := (others => '0'); 
  signal JumpAddress, BranchAddress, ALURes, ALUResOut, MemData : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal func : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
  signal sa : STD_LOGIC_VECTOR(4 downto 0) := (others => '0');
  signal zero : STD_LOGIC := '0';
  signal digits : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal en, PCSrc : STD_LOGIC := '0'; 
  signal RegDst, ExtOp, ALUSrc, Branch, Jump, MemWrite, MemtoReg, RegWrite : STD_LOGIC := '0';
  signal ALUOp : STD_LOGIC_VECTOR(1 downto 0) := (others => '0'); 
  signal BranchType : STD_LOGIC := '0';

  -- registre pipeline 
  signal PCinc_IF_ID, Instruction_IF_ID :  std_logic_vector(31 downto 0) := (others => '0');
  signal PCinc_ID_EX, RD1_ID_EX, RD2_ID_EX, Ext_imm_ID_EX :  std_logic_vector(31 downto 0) := (others => '0');
  signal ALUOp_ID_EX :  std_logic_vector(1 downto 0) := (others => '0');
  signal func_ID_EX :  std_logic_vector(5 downto 0) := (others => '0');
  signal rt_ID_EX, rd_ID_EX, sa_ID_EX :  std_logic_vector(4 downto 0) := (others => '0');
  signal MemtoReg_ID_EX, RegWrite_ID_EX, MemWrite_ID_EX, Branch_ID_EX, ALUSrc_ID_EX, RegDst_ID_EX :  std_logic := '0';

  signal BranchAddress_EX_MEM, ALURes_EX_MEM, RD2_EX_MEM :  std_logic_vector(31 downto 0) := (others => '0');
  signal WA_EX_MEM : std_logic_vector(4 downto 0) := (others => '0');
  signal zero_EX_MEM,  MemtoReg_EX_MEM, RegWrite_EX_MEM, MemWrite_EX_MEM, Branch_EX_MEM :  std_logic := '0';

  signal MemData_MEM_WB, ALURes_MEM_WB :  std_logic_vector(31 downto 0) := (others => '0');
  signal rd_MEM_WB :  std_logic_vector(4 downto 0) := (others => '0');
  signal MemtoReg_MEM_WB, RegWrite_MEM_WB :  std_logic := '0';

begin

  monopulse : MPG port map(en, btn(0), clk);
  inst_IF : IFetch port map(clk, btn(1), en, BranchAddress_EX_MEM, JumpAddress, Jump, PCSrc, Instruction, PCp4);
  inst_ID : ID port map(clk, en, Instruction(25 downto 0), WD, RegWrite, ExtOp, RD1, RD2, Ext_imm, func, sa, rt_ID_EX, rd_ID_EX, WA_EX_MEM);
  inst_UC : UC port map(Instruction(31 downto 26), RegDst, ExtOp, ALUSrc, Branch, Jump, ALUOp, MemWrite, MemtoReg, RegWrite, BranchType);
  inst_EX : EX port map( PCinc_ID_EX,RD1_ID_EX,RD2_ID_EX, Ext_imm_ID_EX,func_ID_EX, sa_ID_EX,ALUSrc_ID_EX, ALUOp_ID_EX,
   BranchAddress,ALURes,zero, RegDst_ID_EX,rd_ID_EX, rt_ID_EX, WA_EX_MEM);
  inst_MEM : MEM port map(clk, en, MemWrite, ALURes, RD2, ALUResOut, MemData);

  -- mux pentru WD  in reg de destinatie
  WD <= MemData when MemtoReg = '1' else ALUResOut;
  PCSrc <= (zero and (not BranchType)) or (not zero and BranchType); 

  JumpAddress <= PCp4(31 downto 28) & Instruction(25 downto 0) & "00";

  with sw(7 downto 5) select
    digits <= Instruction when "000", 
              PCp4 when "001",
              RD1 when "010",
              RD2 when "011",
              Ext_imm when "100",
              ALURes when "101",
              MemData when "110",
              WD when "111",
              (others => 'X') when others; 

  display : SSD port map(clk, digits, an, cat);

  led(9 downto 0) <= ALUOp & RegDst & ExtOp & ALUSrc & Branch & Jump & MemWrite & MemtoReg & RegWrite;

-- IF/ID 
  process(clk)
  begin
    if rising_edge(clk) then
      if en = '1' then
        PCinc_IF_ID <= PCp4;
        Instruction_IF_ID <= Instruction;
      end if;
    end if;
  end process;

  -- ID/EX 
  process(clk)
  begin
    if rising_edge(clk) then
      if en = '1' then
        PCinc_ID_EX <= PCinc_IF_ID;
        RD1_ID_EX <= RD1;
        RD2_ID_EX <= RD2;
        Ext_imm_ID_EX <= Ext_imm;
        ALUOp_ID_EX <= ALUOp;
        func_ID_EX <= func;
        sa_ID_EX <= sa;
        rt_ID_EX <= rt_ID_EX;  
        rd_ID_EX <= rd_ID_EX;
        MemtoReg_ID_EX <= MemtoReg;
        RegWrite_ID_EX <= RegWrite;
        MemWrite_ID_EX <= MemWrite;
        Branch_ID_EX <= Branch;
        ALUSrc_ID_EX <= ALUSrc;
        RegDst_ID_EX <= RegDst;
      end if;
    end if;
  end process;

  -- EX/MEM 
  process(clk)
  begin
    if rising_edge(clk) then
      if en = '1' then
        BranchAddress_EX_MEM <= BranchAddress;
        ALURes_EX_MEM <= ALURes;
        RD2_EX_MEM <= RD2_ID_EX;
        zero_EX_MEM <= zero;
        MemtoReg_EX_MEM <= MemtoReg_ID_EX;
        RegWrite_EX_MEM <= RegWrite_ID_EX;
        MemWrite_EX_MEM <= MemWrite_ID_EX;
        Branch_EX_MEM <= Branch_ID_EX;
        WA_EX_MEM <= WA_EX_MEM;  --iesirea care alege in ce reg se scrie
      end if;
    end if;
  end process;

  -- MEM/WB 
  process(clk)
  begin
    if rising_edge(clk) then
      if en = '1' then
        MemData_MEM_WB <= MemData;
        ALURes_MEM_WB <= ALUResOut;
        rd_MEM_WB <= WA_EX_MEM;
        MemtoReg_MEM_WB <= MemtoReg_EX_MEM;
        RegWrite_MEM_WB <= RegWrite_EX_MEM;
      end if;
    end if;
  end process;
end Behavioral;
