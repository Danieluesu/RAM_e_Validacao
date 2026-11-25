library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UC_PC_ROM is
   port(  
       clk_UC_PC_ROM  : in std_logic;
       rst_UC_PC_ROM  : in std_logic;
       ram_wr_en      : out std_logic;
       address_out    : out unsigned(6 downto 0);
       wr_en_banco    : out std_logic;
       seletor_1_UC   : out std_logic;
       seletor_2_UC   : out std_logic;
       seletor_cte_UC : out std_logic;
       cte_inst_UC    : out signed(31 downto 0); 
       r1_instr_UC    : out unsigned(2 downto 0);
       r2_instr_UC    : out unsigned(2 downto 0);
       wr_instr_UC    : out unsigned(2 downto 0);
       Z              : in  std_logic; -- flag de zero
       OV             : in  std_logic; -- flag de overflow
       N              : in  std_logic;  -- flag de negativo
       seletor_banco  : out std_logic; -- seletor que define se a ULA vai receber o valor do banco de registradores
       seletor_RAM    : out std_logic -- seletor que define se a ULA vai enviar o resultado para a RAM
   );
end entity;

architecture UC_PC_ROM of UC_PC_ROM is

   component PC_ROM is
      port(  
          clk_PC_ROM     : in std_logic;
          rst_PC_ROM     : in std_logic;
          wr_en_PC_ROM   : in std_logic;
          read_en_PC_ROM : in std_logic;
          inst_ROM       : out unsigned(15 downto 0);
          addr_in_PC     : in unsigned(6 downto 0);  -- PC in
          addr_out_PC    : out unsigned(6 downto 0); -- PC out
          addr_add_PC    : out unsigned(6 downto 0)  -- PC + 1
      );
   end component;

   component MUX_PC is
      port(  
          adress_in          : in unsigned(6 downto 0);
          adress_in_add_um   : in unsigned(6 downto 0);  
          address_out        : out unsigned(6 downto 0);
          jump_MUX           : in std_logic;
          cond_or_incond_MUX : in std_logic;
          data_in_MUX        : in signed(6 downto 0)
      );
   end component;

   component UC is
      port(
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
          seletor_banco  : out std_logic; -- seletor que define se a ULA vai receber o valor do banco de registradores
          seletor_RAM    : out std_logic -- seletor que define se a ULA vai enviar o resultado para a RAM
      );
   end component;

   signal pc_wr_en_signal       : std_logic;
   signal rom_read_en_signal    : std_logic;
   signal data_signal           : signed(6 downto 0);
   signal instr_rom             : unsigned(15 downto 0);
   signal jump_signal           : std_logic;
   signal cond_or_incond_signal : std_logic;
   signal aux_outMUX_inPC       : unsigned(6 downto 0);
   signal aux_inMUX_outPC       : unsigned(6 downto 0);
   signal aux_addUM_inMUX       : unsigned(6 downto 0);

begin

   -- Unidade de controle: UC
   sm_inst: UC port map(
                       clk_UC         => clk_UC_PC_ROM,
                       rst_UC         => rst_UC_PC_ROM,
                       pc_wr_en_o     => pc_wr_en_signal,
                       rom_read_en_o  => rom_read_en_signal,
                       banco_wr_en_o  => wr_en_banco,
                       PC_address_out => data_signal,
                       instr          => instr_rom,
                       jump           => jump_signal,
                       cond_or_incond => cond_or_incond_signal,
                       seletor_1      => seletor_1_UC,
                       seletor_2      => seletor_2_UC,
                       seletor_cte    => seletor_cte_UC,
                       cte_inst       => cte_inst_UC,
                       r1_instr       => r1_instr_UC,
                       r2_instr       => r2_instr_UC,
                       wr_instr       => wr_instr_UC,
                       Z              => Z,
                       OV             => OV,
                       N              => N,
                       ram_wr_en_o    => ram_wr_en,
                       seletor_banco  => seletor_banco,
                       seletor_RAM    => seletor_RAM
               );

   -- MUX que escolhe o próximo endereço do PC
   mux_pc_inst: MUX_PC port map(
                               adress_in          => aux_inMUX_outPC,
                               adress_in_add_um   => aux_addUM_inMUX,
                               address_out        => aux_outMUX_inPC,
                               jump_MUX           => jump_signal,
                               cond_or_incond_MUX => cond_or_incond_signal,
                               data_in_MUX        => data_signal
                       );

   -- PC e ROM
   pc_rom_inst: PC_ROM port map(
                               clk_PC_ROM     => clk_UC_PC_ROM,
                               rst_PC_ROM     => rst_UC_PC_ROM,
                               wr_en_PC_ROM   => pc_wr_en_signal,
                               read_en_PC_ROM => rom_read_en_signal,
                               inst_ROM       => instr_rom,
                               addr_in_PC     => aux_outMUX_inPC,
                               addr_out_PC    => aux_inMUX_outPC,
                               addr_add_PC    => aux_addUM_inMUX
                       );

   address_out <= aux_inMUX_outPC;

end architecture;