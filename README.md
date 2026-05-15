# AXI I2C UVM Verification

> SystemVerilog UVM 기반 AXI4-Lite I2C 페리페럴 검증 환경

## 📌 프로젝트 개요

AXI4-Lite 인터페이스를 가진 I2C Master 페리페럴에 대한 체계적인 검증 환경입니다. UVM(Universal Verification Methodology)을 활용하여 Driver-Monitor-Scoreboard 구조로 검증 환경을 구축하고, 다양한 테스트 시나리오를 통해 I2C 프로토콜의 정확성을 검증했습니다.

**개발 기간:** 2026.04.21 ~ 2026.05.08  
**검증 대상:** AXI4-Lite I2C Master IP  

## 🎯 검증 목표

### I2C 프로토콜 검증
- ✅ Write 동작 정확성
- ✅ Read 동작 정확성
- ✅ ACK/NACK 처리
- ✅ Start/Stop Condition
- ✅ 예외 상황 처리

### AXI4-Lite 인터페이스 검증
- ✅ Handshake 프로토콜
- ✅ 레지스터 Read/Write
- ✅ 백프레셔 제어

## 🛠 기술 스택

- **언어**: SystemVerilog
- **방법론**: UVM (Universal Verification Methodology)
- **시뮬레이터**: Questa/ModelSim
- **커버리지**: Functional Coverage

## 📁 프로젝트 구조

```
microblaze_axi_spi_uvm/
├── rtl/
│   └── axi_i2c_master/
│       ├── axi_i2c_top.sv
│       ├── i2c_master.sv
│       └── axi_lite_slave.sv
├── tb/
│   ├── env/
│   │   ├── i2c_env.sv
│   │   ├── i2c_agent.sv
│   │   ├── i2c_driver.sv
│   │   ├── i2c_monitor.sv
│   │   └── i2c_scoreboard.sv
│   ├── sequences/
│   │   ├── i2c_base_seq.sv
│   │   ├── i2c_write_seq.sv
│   │   ├── i2c_read_seq.sv
│   │   └── i2c_random_seq.sv
│   └── tests/
│       ├── i2c_base_test.sv
│       ├── i2c_write_test.sv
│       ├── i2c_wr_test.sv
│       ├── i2c_bad_addr_test.sv
│       └── i2c_corner_test.sv
└── sim/
    ├── Makefile
    └── run.do
```

## 🏗 UVM 검증 환경 구조

<img width="689" height="601" alt="image" src="https://github.com/user-attachments/assets/95f5e466-e8a0-4ffd-858c-abfa80d35f58" />


Driver-Monitor-Scoreboard 구조의 UVM 검증 환경

## ✅ 테스트 시나리오

### 1️⃣ I2C Write Test
**목적:** I2C Write 동작 검증

**시나리오:**
```systemverilog
1. Slave 주소 0x12 설정 (7'h12 + Write bit)
2. Data 0xAA 전송
3. ACK 수신 확인
4. Stop Condition 생성
```

**예상 동작:**
- SDA/SCL 타이밍 정확성
- ACK 비트 정상 수신
- 데이터 전송 완료

---

### 2️⃣ I2C Write/Read Test
**목적:** Write 후 Read로 데이터 검증

**시나리오:**
```systemverilog
1. Write: 0x12 주소에 0xAA 쓰기
2. Read: 0x12 주소에서 데이터 읽기
3. 읽은 값이 0xAA인지 확인
```

**검증 포인트:**
- Write/Read 모드 전환
- 데이터 일치성
- 연속 동작 안정성

---

### 3️⃣ Bad Address NACK Test
**목적:** 잘못된 주소 접근 시 NACK 처리 검증

**시나리오:**
```systemverilog
1. 존재하지 않는 주소 0x7F 접근
2. NACK 수신 확인
3. Stop Condition 생성
4. 에러 플래그 확인
```

**예상 동작:**
- NACK 비트 감지
- 전송 중단
- 에러 상태 레지스터 업데이트

---

### 4️⃣ Total Test
**목적:** 다양한 시나리오 종합 검증

**포함 내용:**
- Random address (0x00 ~ 0x7F)
- Random data (0x00 ~ 0xFF)
- Write/Read 조합
- 연속 전송

---

### 5️⃣ Corner Case Test
**목적:** 경계 조건 및 예외 상황 검증

**시나리오:**
- 최소 주소 (0x00)
- 최대 주소 (0x7F)
- 연속 Start Condition
- Back-to-back 전송
- Clock Stretching

## 🚀 실행 방법

### 환경 설정
```bash
# UVM 라이브러리 경로 설정
export UVM_HOME=/path/to/uvm-1.2

# Questa 설정
export QUESTA_HOME=/path/to/questa
```

### 시뮬레이션 실행

#### 개별 테스트 실행
```bash
# Write Test
make test TEST=i2c_write_test

# Write/Read Test
make test TEST=i2c_wr_test

# Bad Address Test
make test TEST=i2c_bad_addr_test

# Total Test
make test TEST=i2c_total_test

# Corner Case Test
make test TEST=i2c_corner_test
```

#### 모든 테스트 실행
```bash
make all
```

#### GUI 모드 실행
```bash
make gui TEST=i2c_write_test
```

### Makefile 주요 타겟
```makefile
compile   : RTL 및 TB 컴파일
test      : 특정 테스트 실행
all       : 모든 테스트 실행
clean     : 시뮬레이션 파일 정리
coverage  : 커버리지 리포트 생성
```

## 📊 검증 결과

### 테스트 통과율
```
✅ i2c_write_test      : PASS
✅ i2c_wr_test         : PASS
✅ i2c_bad_addr_test   : PASS
✅ i2c_total_test      : PASS
✅ i2c_corner_test     : PASS

Total: 5/5 (100%)
```

### 파형 분석 예시

#### I2C Write Sequence
```
SCL  : ‾‾‾‾\___/‾‾‾\___/‾‾‾\___/‾‾‾\___
SDA  : ‾‾‾‾‾\_S_|_A6_|_A5_|_A4_|_A3_|_A_
       Start   Addr[6:0]        R/W  ACK
```

#### I2C Read Sequence
```
SCL  : ___/‾‾‾\___/‾‾‾\___/‾‾‾\___/‾‾‾\
SDA  : ___|_D7_|_D6_|_D5_|_D4_|_D3_|_N_
       Data[7:0]                    NACK
```

## 🔧 Troubleshooting

### 1. 커버리지 중심 검증의 한계

**문제:**  
단순히 툴이 보여주는 커버리지 히트에만 집중하여, 예외 상황에서 시스템의 실제 동작을 충분히 검증하지 못했습니다.

**개선 방향:**
- NACK 처리 후 FSM 복귀 검증
- 타임아웃 상황 테스트 추가
- 버스 에러 발생 시 복구 메커니즘 검증
- Assertion 기반 검증 강화

### 2. Scoreboard 비교 로직

**문제:**  
예상값(expected)과 실제값(actual) 비교 시 타이밍 이슈 발생

**해결:**
```systemverilog
// Before
if (actual_data == expected_data) ...

// After - Clock 기준 샘플링
@(posedge clk);
if (actual_data == expected_data) ...
```

## 📚 배운 점

### 1. UVM 검증의 체계화
Driver-Monitor-Scoreboard 구조에서 각 컴포넌트의 역할이 명확해지면서, 랜덤 테스트와 directed test를 조합하는 검증 방법론을 배웠습니다.

**주요 개념:**
- **Driver**: Stimulus 생성 및 DUT 인터페이스 구동
- **Monitor**: DUT 출력 관찰 및 트랜잭션 수집
- **Scoreboard**: 예상값과 실제값 비교
- **Sequence**: 테스트 시나리오 정의

### 2. 검증 시나리오 세분화
단순 기능 테스트를 넘어서 write test, write/read test, bad address NACK test, corner case test로 검증 시나리오를 체계화했습니다.

### 3. SystemVerilog 고급 기능
- Constrained Random Stimulus
- Functional Coverage
- Assertion-Based Verification
- Interface와 Modport

### 4. 디버깅 전략
- 파형 분석을 통한 타이밍 검증
- UVM Report를 활용한 로그 분석
- Coverage hole 분석

## 🎓 향후 개선 방향

- [ ] **Assertion 추가**: SVA(SystemVerilog Assertion)로 프로토콜 검증 강화
- [ ] **Coverage 확장**: Cross coverage, Transition coverage 추가
- [ ] **SPI 검증 환경**: SPI 페리페럴에도 동일한 UVM 환경 적용
- [ ] **Formal 검증**: 상태 공간 탐색으로 모든 경우의 수 검증
- [ ] **Regression Test**: 자동화된 회귀 테스트 환경 구축

## 🔗 관련 레포지토리

- **RTL & Vitis Design**: [microblaze_axi_i2c_spi](https://github.com/yeoinseok/microblaze_axi_i2c_spi)

## 📄 참고 자료

- [UVM 1.2 User Guide](https://www.accellera.org/downloads/standards/uvm)
- [SystemVerilog LRM](https://ieeexplore.ieee.org/document/8299595)
- [I2C Specification](https://www.nxp.com/docs/en/user-guide/UM10204.pdf)
- [Verification Academy](https://verificationacademy.com/)

## 📄 라이선스

이 프로젝트는 개인 학습 목적으로 작성되었습니다.

---

**Contact**: [GitHub](https://github.com/yeoinseok)
