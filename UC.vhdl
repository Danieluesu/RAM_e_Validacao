library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UC is
    port (  
         clk_UC         : in  std_logic;
         rst_UC         : in  std_logic;
         pc_wr_en_o     : out std_logic;
         banco_wr_en_o  : out std_logic;
         ram_wr_en_o    : out std_logic;
         rom_read_en_o  : out std_logic;
         PC_address_out : out signed(6 downto 0); -- endereco absoluto ou salto cte   
         instr          : in  unsigned(15 downto 0); -- instrução a ser decodificada
         jump           : out std_logic; -- flag para saber se tem ou nao salto
         cond_or_incond : out std_logic; -- 0 = condicional, 1 = incondicional 
         seletor_1      : out std_logic; -- seletores que vao entrar na ULA 
         seletor_2      : out std_logic; -- e definem a operacao  
         seletor_cte    : out std_logic; -- seletor que define se a ULA vai receber uma constante
         cte_inst       : out signed(31 downto 0); 
         r1_instr       : out unsigned(2 downto 0); -- registrador 1
         r2_instr       : out unsigned(2 downto 0); -- registrador 2
         wr_instr       : out unsigned(2 downto 0); -- registrador de destino
         Z              : in  std_logic; -- flag de zero
         OV             : in  std_logic; -- flag de overflow
         N              : in  std_logic;  -- flag de negativo
         seletor_banco  : out std_logic; -- seletor que define se o dado que vai ser escrito no banco vai receber um valor ou nao da RAM
         seletor_RAM    : out std_logic -- seletor que define se a ULA vai enviar o resultado para a RAM
    );    
end entity;

architecture a_UC of UC is

        component StateMachine is
            port (  
                 clk_SM : in  std_logic;
                 rst_SM : in  std_logic;
                 state  : out unsigned(1 downto 0)
            );
        end component;

        component registrador is
            port( 
                clk_reg   : in std_logic;
                rst_reg   : in std_logic;
                wr_en_reg : in std_logic;
                data_in   : in signed(31 downto 0);
                data_out  : out signed(31 downto 0)
            );
        end component;

        signal state_UC              : unsigned(1 downto 0); -- conexao auxiliar entre a maquina de estados e a UC
        signal opcode                : unsigned(3 downto 0);
        signal data_signal           : signed(6 downto 0); -- complemento de 2
        signal rd                    : unsigned(2 downto 0); -- registrador de destino
        signal rs1                   : unsigned(2 downto 0); -- registrador 1
        signal rs2                   : unsigned(2 downto 0); -- registrador 2
        signal preenche_B            : unsigned(25 downto 0); -- sinal para preencher os 32 bits da constante
        signal preenche_C            : unsigned(25 downto 0); -- sinal para preencher os 32 bits da constante
        signal jump_signal           : std_logic; -- vai ter salto?
        signal cond_or_incond_signal : std_logic; -- condicional ou incondicional?
        signal ULA_activate          : std_logic; -- sinal que ativa a ULA quando a instrucao for ADD, ADDI, SUB, SUBI
        signal numero_Z              : signed(31 downto 0);
        signal numero_N              : signed(31 downto 0);
        signal numero_OV             : signed(31 downto 0);
        signal Z_temp                : signed(31 downto 0);
        signal N_temp                : signed(31 downto 0);
        signal OV_temp               : signed(31 downto 0);

begin

  sm_inst: StateMachine port map(
                                clk_SM => clk_UC,
                                rst_SM => rst_UC,
                                state  => state_UC -- 01 significa decodificar a instrucao
                        );

  numero_Z  <= (31 downto 1 => '0') & Z;
  numero_N  <= (31 downto 1 => '0') & N;
  numero_OV <= (31 downto 1 => '0') & OV;

  Z_flag: registrador port map(
                              clk_reg   => clk_UC,
                              rst_reg   => rst_UC,
                              wr_en_reg => ULA_activate,
                              data_in   => numero_Z,
                              data_out  => Z_temp
                      );

  N_flag: registrador port map(
                              clk_reg   => clk_UC,
                              rst_reg   => rst_UC,
                              wr_en_reg => ULA_activate,
                              data_in   => numero_N,
                              data_out  => N_temp
                      );

  OV_flag: registrador port map(
                               clk_reg   => clk_UC,
                               rst_reg   => rst_UC,
                               wr_en_reg => ULA_activate,
                               data_in   => numero_OV,
                               data_out  => OV_temp
                       );

  opcode     <= unsigned(instr(15 downto 12)) when state_UC = "01" else (others => '0');
  rd         <= unsigned(instr(11 downto 9))  when state_UC = "01" else (others => '0');
  rs1        <= unsigned(instr(8 downto 6))   when state_UC = "01" else (others => '0');
  rs2        <= unsigned(instr(5 downto 3))   when state_UC = "01" else (others => '0');
  preenche_B <= (25 downto 0 => '0');
  preenche_C <= (25 downto 0 => '0');

  ULA_activate <= '1' when state_UC = "01" and
                          (opcode = "0010" or  -- ADD
                           opcode = "0011" or  -- ADDI
                           opcode = "0100" or  -- SUBI
                           opcode = "0101")   -- SUB
                  else '0';


-- FORMATOS DE INSTRUCOES:

-- A: (15:12) OPCODE | (11:9) RD | (8:6) RS1 | (5:3) RS2 
-- B: (15:12) OPCODE | (11:9) RD | (8:0) CTE
-- C: (15:12) OPCODE | (11:9) RD | (8:6) RS1 | (5:0) CTE
-- D: (15:12) OPCODE | (11:0) CTE  


-- LD   (FORMATO B) 
-- 0001

-- ADD  (FORMATO A)
-- 0010

-- ADDI (FORMATO C) e os 6 bits menos significativos sao diferentes de 0
-- 0011

-- SUBI (FORMATO C) e os 6 bits menos significativos sao diferentes de 0
-- 0100

-- SUB  (FORMATO C) (rs1 - rs2 e guarda o resultado em rs1)
-- 0101

-- MOV  (FORMATO C) (carrega o valor de rs1 para rd) e os 6 bits menos significativos sao iguais à 0
-- 0110

-- JUMP (FORMATO D) incondicional, os 7 bits menos significativos sao o endereço
-- 0111 

-- BLE (FORMATO D) (<=) condicional Z = 1 or N != OV
-- 1000

-- BPL (FORMATO D) (>) condicional Z = 0 and N = OV
-- 1001

-- LW (FORMATO C) (carrega o valor da RAM para um registrador) 
-- 1010 LW rd, cte(rs1) => rd <- RAM[cte + valor_rs1]

-- SW (FORMATO C) (armazena o valor de um registrador na RAM) 
-- 1011 SW rd, cte(rs1) => RAM[cte + valor_rs1] <- rd

-- DEC (FORMATO B)
-- 1100 DEC rd, cte

seletor_1 <= '1' when state_UC = "01" and opcode = "0001" else
             '0' when state_UC = "01" and opcode = "0010" else
             '0' when state_UC = "01" and opcode = "0011" and unsigned(instr(5 downto 0)) /= "000000" else
             '0' when state_UC = "01" and opcode = "0100" else
             '0' when state_UC = "01" and opcode = "0101" else
             '1' when state_UC = "01" and opcode = "0110" and unsigned(instr(5 downto 0)) = "000000" else
             '0' when state_UC = "01" and opcode = "1010" else
             '0' when state_UC = "01" and opcode = "1011" else
             '0' when state_UC = "01" and opcode = "1100" else
             '1';

seletor_2 <= '0' when state_UC = "01" and opcode = "0001" else
             '0' when state_UC = "01" and opcode = "0010" else
             '0' when state_UC = "01" and opcode = "0011" and unsigned(instr(5 downto 0)) /= "000000" else
             '1' when state_UC = "01" and opcode = "0100" else
             '1' when state_UC = "01" and opcode = "0101" else
             '0' when state_UC = "01" and opcode = "0110" and unsigned(instr(5 downto 0)) = "000000" else
             '0' when state_UC = "01" and opcode = "1010" else
             '0' when state_UC = "01" and opcode = "1011" else
             '1' when state_UC = "01" and opcode = "1100" else
             '1';

seletor_cte <= '1' when state_UC = "01" and opcode = "0001" else
               '0' when state_UC = "01" and opcode = "0010" else
               '1' when state_UC = "01" and opcode = "0011" and unsigned(instr(5 downto 0)) /= "000000" else
               '1' when state_UC = "01" and opcode = "0100" else
               '0' when state_UC = "01" and opcode = "0101" else
               '0' when state_UC = "01" and opcode = "0110" and unsigned(instr(5 downto 0)) = "000000" else
               '1' when state_UC = "01" and opcode = "1010" else
               '1' when state_UC = "01" and opcode = "1011" else
               '1' when state_UC = "01" and opcode = "1100" else
               '1';

wr_instr <= rd when state_UC = "01"    and
                     (opcode = "0001"  or
                      opcode = "0010"  or
                     (opcode = "0011"  and unsigned(instr(5 downto 0)) /= "000000") or
                     (opcode = "0100"  and unsigned(instr(5 downto 0)) /= "000000") or
                      opcode = "0101"  or
                     (opcode = "0110"  and unsigned(instr(5 downto 0)) = "000000") or
                      opcode = "1010" or 
                      opcode = "1100") else      
            (others => '0');

r1_instr <= rs1 when state_UC = "01"    and
                      (opcode = "0010"  or
                       opcode = "0011"  or
                       opcode = "0100"  or
                       opcode = "1010"  or
                       opcode = "1011") else
            rd when opcode = "0101"     and state_UC = "01" else 
            rd when opcode = "0110"     and state_UC = "01" else
            rd when opcode = "1100"     and state_UC = "01" else
            (others => '0');

r2_instr <= rs2 when state_UC = "01"    and
                      (opcode = "0001"  or
                       opcode = "0010") else
            rs1 when opcode = "0101" and state_UC = "01" else 
            rs1 when opcode = "0110" and state_UC = "01" else
            rd  when opcode = "1011" and state_UC = "01" else -- SW
            rd  when opcode = "1010" and state_UC = "01" else -- LW
            (others => '0');

cte_inst <= signed(preenche_B & unsigned(instr(5 downto 0)))
                when state_UC = "01" and opcode = "0001" else
            signed(preenche_C & unsigned(instr(5 downto 0)))
                when state_UC = "01" and opcode = "0011" else
            signed(preenche_C & unsigned(instr(5 downto 0)))
                when state_UC = "01" and opcode = "0100" else
            signed(preenche_C & unsigned(instr(5 downto 0)))
                when state_UC = "01" and opcode = "1010" else
            signed(preenche_C & unsigned(instr(5 downto 0)))
                when state_UC = "01" and opcode = "1011" else
            signed(preenche_B & unsigned(instr(5 downto 0)))
                when state_UC = "01" and opcode = "1100" else
            (others => '0');

seletor_banco <= '1' when state_UC = "01" and
                        (opcode = "0001" or
                         opcode = "0010" or
                         opcode = "0011" or
                         opcode = "0100" or
                         opcode = "0101" or
                         opcode = "0110" or 
                         opcode = "1100") else
                 '0' when  state_UC = "01" and
                        opcode = "1010" else
                 '0';

seletor_RAM <= '1' when state_UC = "01" and
                        (opcode = "1010" or
                         opcode = "1011") else
               '0';

  -- SALTOS
 
  jump_signal           <= '1' when opcode = "0111" else
                           '1' when opcode = "1000" and (Z_temp = to_signed(1, 32) or N /= OV) else
                           '1' when opcode = "1001" and (Z_temp = to_signed(0, 32) and N = OV) else
                           '0';

  data_signal           <= signed(instr(6 downto 0)) when opcode = "0111" or 
                                                          opcode = "1000" or   
                                                          opcode = "1001" else
                           (others => '0');

  cond_or_incond_signal <= '1' when jump_signal = '1' and opcode = "0111" else
                           '0' when jump_signal = '1' and opcode = "1000" else
                           '0' when jump_signal = '1' and opcode = "1001" else
                           '0';

  rom_read_en_o <= '1' when rst_UC = '0' else
                   '0';

  banco_wr_en_o <= '1'
    when state_UC = "01"
     and rst_UC = '0'
     and (
         opcode = "0001" or  -- LD
         opcode = "0010" or  -- ADD
         opcode = "0011" or  -- ADDI
         opcode = "0100" or  -- SUB
         opcode = "0101" or  -- SUBI
         opcode = "0110" or    -- MOV
         opcode = "1010"      -- LW
     )
    else '0';

  pc_wr_en_o    <= '1' when state_UC = "01" and rst_UC = '0' else
                   '0'; 

  ram_wr_en_o    <= '1' when state_UC = "01" and rst_UC = '0' 
                    and opcode = "1011" else
                    '0'; 
  
  PC_address_out <= data_signal;
  jump           <= jump_signal;
  cond_or_incond <= cond_or_incond_signal;

end architecture;