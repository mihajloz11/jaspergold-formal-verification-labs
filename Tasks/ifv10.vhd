library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ifv10 is
  port(
    clk, rst : in  std_logic;

    -- Zadatak 1 
    RT_p1, RDY_p1, START_p1, ENDD_p1 : out std_logic;

    -- Zadatak 2
    ER_p2 : out std_logic;

    -- Zadatak 3 
    ER_p3, RDY_p3 : out std_logic;

    -- Zadatak 4 
    RDY_p4, START_p4 : out std_logic;

    -- Zadatak 5 
    ENDD_p5, STOP_p5, ER_p5, RDY_p5, START_p5 : out std_logic;

    -- Zadatak 6 
    ENDD_p6, STOP_p6, ER_p6, RDY_p6 : out std_logic;

    -- Zadatak 7 
    ENDD_p7, START_p7, STATUS_VALID_p7, INSTARTSV_p7 : out std_logic;

    -- Zadatak 8
    RT_p8, ENABLE_p8 : out std_logic;

    -- Zadatak 9
    RDY_p9, START_p9, INTERRUPT_p9 : out std_logic;

    -- Zadatak 10
    ACK_p10, REQ_p10 : out std_logic
  );
end ifv10;

architecture rtl of ifv10 is
  signal cnt : unsigned(3 downto 0) := (others => '0');

  -- t = broj takta od 1
  signal t   : unsigned(3 downto 0);
begin

  -- brojač za sve signale
  process(clk, rst)
  begin
    if rst = '1' then
      cnt <= (others => '0');
    elsif rising_edge(clk) then
      cnt <= cnt + 1;
    end if;
  end process;

  t <= cnt + 1;

  -- Z1 / Slika 3.11
  RT_p1    <= '1' when (t <= "0100") or (t = "1100") or (t = "1101") else '0';
  RDY_p1   <= '1' when (t = "0111") or (t = "1000") else '0';
  ENDD_p1  <= '1' when (t = "1001") else '0';
  START_p1 <= '1' when (t = "1100") or (t = "1101") else '0';

  -- Z2
  ER_p2 <= '1' when (t >= "0010" and t <= "0100") or
                    (t >= "1001" and t <= "1011")
          else '0';

 -- Z3
  ER_p3  <= '1' when (t = "0010") or (t = "0011") or
                    (t >= "1000" and t <= "1010") or
                    (t = "1101") or (t = "1110")
          else '0';

  RDY_p3 <= '1' when (t >= "0011" and t <= "0101") or
                    (t = "1001") or
                    (t = "1110")
          else '0';

  -- Z4
  START_p4 <= '1' when (t = "0011") or (t = "0100") else '0';
  RDY_p4   <= '1' when (t = "1001") or (t = "1010") else '0';

  -- Z5
  STOP_p5  <= '0';
  RDY_p5   <= '1' when (t >= "0010" and t <= "0100") or
                     (t >= "1001" and t <= "1101")
             else '0';
  ENDD_p5  <= '1' when (t = "0100") else '0';
  START_p5 <= '1' when (t = "1010") or (t = "1011") else '0';
  ER_p5    <= '1' when (t = "1101") else '0';

  -- Z6
  RDY_p6  <= '1' when (t >= "0010" and t <= "0100") or
                    (t >= "0110" and t <= "1001") or
                    (t >= "1011" and t <= "1101")
           else '0';
  ENDD_p6 <= '1' when (t = "0011") or (t = "0100") else '0';
  STOP_p6 <= '1' when (t = "0111") or (t = "1000") else '0';
  ER_p6   <= '1' when (t = "1100") or (t = "1101") else '0';

  -- Z7
  INSTARTSV_p7    <= '1' when (t >= "0011" and t <= "1011") else '0';
  ENDD_p7         <= '1' when (t = "0100") or (t = "0101") else '0';
  START_p7        <= '1' when (t = "0111") or (t = "1000") else '0';
  STATUS_VALID_p7 <= '1' when (t = "1101") or (t = "1110") else '0';

  -- Z8
  RT_p8     <= '1' when (t <= "0011") else '0';
  ENABLE_p8 <= '1' when (t = "0110") or (t = "0111") else '0';

  -- Z9
  RDY_p9       <= '1' when (t >= "0010" and t <= "1010") else '0';
  START_p9     <= '1' when (t >= "0110" and t <= "1010") else '0';
  INTERRUPT_p9 <= '1' when (t = "1011") or (t = "1100") else '0';

  -- Z10
  REQ_p10 <= '1' when (t = "0001") or (t = "0010") else '0';
  ACK_p10 <= '1' when (t = "0110") or (t = "0111") else '0';

end rtl;

