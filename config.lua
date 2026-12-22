Config = {}

-- โมเดลหุ่นซ้อมตี (mp_m_freemode_01 = ตัวละครเริ่มต้นตอนสร้างตัว)
Config.PedModel = 'mp_m_freemode_01'

-- เลือดสูงสุดของหุ่นโซนปกติ (200 = เท่าผู้เล่นปกติใน FiveM; GTA base 100 + 100 = 200)
Config.MaxHealth = 200

-- เวลาเกิดใหม่หลังหุ่นล้ม/ตาย (มิลลิวินาที)
Config.RespawnDelay = 2500

-- ระยะสูงสุดที่หุ่นกระเด็นได้ก่อนจะดึงกลับจุดเดิม (เมตร)
Config.MaxDriftDistance = 6.0

-- ระยะที่ผู้เล่นเข้าใกล้แล้วค่อยสร้างหุ่น (ประหยัดเครื่อง)
Config.SpawnRadius = 90.0

-- รีเซ็ตเลือดเต็มอัตโนมัติถ้าไม่โดนตีเกินกี่วินาที (ตั้ง 0 เพื่อปิด)
Config.AutoHealSeconds = 6

-- ท่าปั้มยา (ตรงกับ OrbitalX_esport)
Config.PainkillerAnim = {
    dict = 'anim@heists@narcotics@funding@gang_idle',
    anim = 'gang_chatting_idle01',
}

-- โหมดของหุ่น:
-- 'stand'      = ยืนปกติ (ตีล้ม/ตายได้ เกิดใหม่เอง)
-- 'painkiller' = ทำท่าปั้มยา (ตีล้ม/ตายได้ เกิดใหม่เอง)
-- 'immortal'   = ยืนแข็ง ไม่ขยับ/ไม่ล้ม ตีไม่ตาย (โชว์ดาเมจทุกฮิต)
Config.Dummies = {
    -- โซน 1: ซ้อมตีปกติ (สลับ ยืน + ท่าปั้มยา)
    { label = 'DUMMY #1',      mode = 'stand',      coords = vector4(-385.26, 1210.94, 325.64, 85.75) },
    { label = 'DUMMY #2 [ยา]', mode = 'painkiller', coords = vector4(-386.49, 1206.47, 325.64, 64.67) },
    { label = 'DUMMY #3',      mode = 'stand',      coords = vector4(-387.87, 1202.39, 325.64, 76.76) },
    { label = 'DUMMY #4 [ยา]', mode = 'painkiller', coords = vector4(-389.23, 1198.21, 325.64, 75.08) },

    -- โซน 2: ยืนแข็ง ตีไม่ตาย
    { label = 'IMMORTAL #1',   mode = 'immortal',   coords = vector4(-415.13, 1218.30, 325.64, 252.79) },
    { label = 'IMMORTAL #2',   mode = 'immortal',   coords = vector4(-413.56, 1222.31, 325.64, 251.83) },
    { label = 'IMMORTAL #3',   mode = 'immortal',   coords = vector4(-412.31, 1226.51, 325.64, 244.82) },
    { label = 'IMMORTAL #4',   mode = 'immortal',   coords = vector4(-411.26, 1230.53, 325.64, 253.22) },
}
