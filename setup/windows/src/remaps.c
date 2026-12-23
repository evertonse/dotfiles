// clang --target=x86_64-w64-windows-gnu -fdefer-ts -std=gnu2x setup/windows/src/remaps.c -o setup/windows/src/remaps.exe -mwindows -luser32 -O3

#define WIN32_LEAN_AND_MEAN
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <windows.h>

#define defer _Defer

#if 0
#  define MULTITHREAD 0
#  define DEBUGGING 1
#else
#  define MULTITHREAD 1
#  define DEBUGGING 0
#endif

#if DEBUGGING == 1
#include <assert.h>
#else
#define assert(x)
#define printf(...)
#endif

#define VK_CAPSLOCK VK_CAPITAL
#define KeyDown 0
#define KeyUp KEYEVENTF_KEYUP

#define size_of(x) (sizeof(x))
#define count_of(x) ((size_of(x) / size_of(x[0])) / ((!(size_of(x) % size_of(x[0])))))

static bool vk_is_extended(BYTE vk) {
   switch (vk) {
      case VK_INSERT:   case VK_DELETE:
      case VK_HOME:     case VK_END:
      case VK_PRIOR:    case VK_NEXT:
      case VK_UP:       case VK_DOWN:
      case VK_LEFT:     case VK_RIGHT:
      case VK_RCONTROL: case VK_RMENU:
      case VK_NUMLOCK:  case VK_DIVIDE:
      case VK_SNAPSHOT: case VK_CANCEL:
         return true;
      default:
         return false;
   }
}

static HINSTANCE curresnt_instance;
static HHOOK keyboard_hook;
static HHOOK mouse_hook;

WORD scan_codes[256] = {0};
BOOL physical_keydown[256] = {0};
BOOL logical_keydown[256] = {0};

BOOL logical_champions_only_down_by[] = {
    ['Q'] = 0, ['W'] = 0, ['E'] = 0, ['R'] = 0,
    ['C'] = 0, ['S'] = 0,
    ['B'] = 0 // Right mouse button
};

enum {KEY_UP, KEY_DOWN, KEY_PRESSED, KEY_RELEASED} key_state[count_of(physical_keydown)];

const char *key_state_to_string(int state) {
   if (KEY_UP       == state) return "KEY_UP";
   if (KEY_DOWN     == state) return "KEY_DOWN";
   if (KEY_PRESSED  == state) return "KEY_PRESSED";
   if (KEY_RELEASED == state) return "KEY_RELEASED";
   return "KEY_UNKOWN";
}

void track_key_state(const KBDLLHOOKSTRUCT *k, WPARAM wParam) {
   BOOL down = (wParam == WM_KEYDOWN || wParam == WM_SYSKEYDOWN);
   BOOL up = (wParam == WM_KEYUP || wParam == WM_SYSKEYUP);
   if (!down && !up) return;

   BYTE vk = (BYTE)k->vkCode;
   if (down) logical_keydown[vk] = TRUE;
   if (up) logical_keydown[vk] = FALSE;

   if (!(k->flags & LLKHF_INJECTED)) {
      if (down) {
         key_state[vk] = physical_keydown[vk] ? KEY_DOWN : KEY_PRESSED;
         physical_keydown[vk] = TRUE;
      }
      if (up) {
         key_state[vk] = physical_keydown[vk] ? KEY_RELEASED : KEY_UP;
         physical_keydown[vk] = FALSE;
      }
   }
}

void track_key_state_end(const KBDLLHOOKSTRUCT *k, WPARAM wParam) {
   BOOL down = (wParam == WM_KEYDOWN || wParam == WM_SYSKEYDOWN);
   BOOL up = (wParam == WM_KEYUP || wParam == WM_SYSKEYUP);
   if (!down && !up) return;

   BYTE vk = (BYTE)k->vkCode;
   if (!(k->flags & LLKHF_INJECTED)) {
      if (down) key_state[vk] = KEY_DOWN;
      if (up) key_state[vk] = KEY_UP;
   }
}

const char *LEAGUE_PROCESS_NAME = "League of Legends (TM) Client";

static BOOL process_is(HWND hwnd, const char *exe_name) {
   DWORD pid = 0;
   GetWindowThreadProcessId(hwnd, &pid);
   if (!pid) return FALSE;

   HANDLE h = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
   if (!h) return FALSE;

   char path[MAX_PATH];
   DWORD len = sizeof(path);
   BOOL ok = QueryFullProcessImageNameA(h, 0, path, &len);
   CloseHandle(h);
   if (!ok) return FALSE;

   const char *base = strrchr(path, '\\');
   base = base ? base + 1 : path;
   return _stricmp(base, exe_name) == 0;
}

BOOL is_league_active(void) {
   HWND fg = GetForegroundWindow();
   if (!fg) return FALSE;

   char title[256] = {0};
   GetWindowTextA(fg, title, sizeof(title));
   return strstr(title, LEAGUE_PROCESS_NAME) != NULL;
}

BOOL is_deadlock_active(void) {
   HWND fg = GetForegroundWindow();
   return fg && process_is(fg, "deadlock.exe");
}

BOOL is_normal_active(void) { return TRUE; }

typedef enum { GAME_NORMAL, GAME_LEAGUE, GAME_DEADLOCK, GAME_COUNT } Game;

static const char *game_names[GAME_COUNT] = {
   [GAME_NORMAL]   = "Normal",
   [GAME_LEAGUE]   = "League",
   [GAME_DEADLOCK] = "Deadlock",
};

static BOOL (*const game_detect[GAME_COUNT])(void) = {
   [GAME_NORMAL]   = is_normal_active,
   [GAME_LEAGUE]   = is_league_active,
   [GAME_DEADLOCK] = is_deadlock_active,
};

static Game detect_game(void) {
   for (int g = GAME_COUNT - 1; g > GAME_NORMAL; g--) {
      if (game_detect[g]()) return (Game)g;
   }
   return GAME_NORMAL;
}

volatile LONG current_game = GAME_NORMAL;
#define get_game() ((Game)InterlockedCompareExchange(&current_game, GAME_NORMAL, GAME_NORMAL))

#define MAX_INPUTS (64 + count_of(scan_codes))
static INPUT input_buffer[MAX_INPUTS];
static UINT input_count = 0;

static void send_scancode(WORD vk, DWORD flags) {
   assert(input_count < MAX_INPUTS);

   INPUT *in = &input_buffer[input_count++];
   ZeroMemory(in, sizeof(INPUT));
   in->type = INPUT_KEYBOARD;
   in->ki.wScan = scan_codes[vk];
   in->ki.dwFlags = KEYEVENTF_SCANCODE | flags;
   if (vk_is_extended(vk)) in->ki.dwFlags |= KEYEVENTF_EXTENDEDKEY;
}

static void flush_inputs_sync(void) {
   if (!input_count) return;
   SendInput(input_count, input_buffer, sizeof(INPUT));
   input_count = 0;
}

#if MULTITHREAD == 1
#define flush_inputs flush_inputs_async
#else
#define flush_inputs flush_inputs_sync
#endif

#define QUEUE_SIZE 64

typedef struct {
   INPUT inputs[MAX_INPUTS];
   int count;
} InputBatch;

static InputBatch queue[QUEUE_SIZE];
static atomic_int queue_head = 0;
static atomic_int queue_tail = 0;
static HANDLE queue_event;

static void flush_inputs_async(void) {
   if (!input_count) return;
   int head = atomic_load_explicit(&queue_head, memory_order_relaxed);
   int next = (head + 1) % QUEUE_SIZE;
   if (next != atomic_load_explicit(&queue_tail, memory_order_acquire)) {
      memcpy(queue[head].inputs, input_buffer, input_count * sizeof(INPUT));
      queue[head].count = input_count;
      atomic_store_explicit(&queue_head, next, memory_order_release);
      SetEvent(queue_event);
   }
   input_count = 0;
}

static DWORD WINAPI input_sender_thread(LPVOID unused) {
   (void)unused;
   while (true) {
      WaitForSingleObject(queue_event, INFINITE);
      int tail = atomic_load_explicit(&queue_tail, memory_order_relaxed);
      while (tail != atomic_load_explicit(&queue_head, memory_order_acquire)) {
         SendInput(queue[tail].count, queue[tail].inputs, sizeof(INPUT));
         tail = (tail + 1) % QUEUE_SIZE;
         atomic_store_explicit(&queue_tail, tail, memory_order_release);
      }
   }
   return 0;
}

void init_input_sender(void) {
   queue_event = CreateEvent(NULL, FALSE, FALSE, NULL);
   HANDLE sender = CreateThread(NULL, 0, input_sender_thread, NULL, 0, NULL);
   SetThreadPriority(sender, THREAD_PRIORITY_HIGHEST);
   SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_HIGHEST);
}

#define VK_CHAMPION_ONLY VK_F9

static void send_scancode_champion_only_down(WORD key) {
   send_scancode(VK_CHAMPION_ONLY, KeyDown);
   logical_champions_only_down_by[key] = true;
}

static void send_scancode_champion_only_up(WORD key) {
   if (!logical_champions_only_down_by[key]) return;
   logical_champions_only_down_by[key] = false;
   for (size_t i = 0; i < count_of(logical_champions_only_down_by); i++) {
      if (logical_champions_only_down_by[i]) return;
   }
   send_scancode(VK_CHAMPION_ONLY, KeyUp);
}

LRESULT CALLBACK mouse_procedure(int code, WPARAM wParam, LPARAM lParam) {
   if (get_game() != GAME_LEAGUE) {
      return CallNextHookEx(NULL, code, wParam, lParam);
   }

   if (HC_ACTION == code) {
      if (wParam == WM_RBUTTONDOWN) {
         send_scancode_champion_only_down('B');
         send_scancode('C', KeyDown);
         send_scancode('C', KeyUp);
         send_scancode('C', KeyDown);
         send_scancode('C', KeyUp);
         flush_inputs();
         return 1;
      }

      if (WM_RBUTTONUP == wParam) {
         send_scancode('C', KeyDown);
         send_scancode('C', KeyUp);
         send_scancode('C', KeyDown);
         send_scancode('C', KeyUp);
         send_scancode_champion_only_up('B');
         flush_inputs();
         return 1;
      }
   }

   return CallNextHookEx(NULL, code, wParam, lParam);
}

void release_all_logical_keys(void) {
   for (int vk = 0; vk < count_of(scan_codes); vk++) {
      if (logical_keydown[vk] && !physical_keydown[vk]) {
         send_scancode(vk, KeyUp);
         logical_keydown[vk] = FALSE;
         key_state[vk] = KEY_UP;
      }
   }
   flush_inputs();

   for (size_t i = 0; i < count_of(logical_champions_only_down_by); i++) {
      logical_champions_only_down_by[i] = false;
   }
}

constexpr int MAX_KEYS = 8;

typedef struct {
   const BYTE  trigger[MAX_KEYS + 1];
   const WCHAR output[MAX_KEYS + 1];
   const BYTE  output_vk;
   bool  active;
} KeyRemap;

static KeyRemap symbol_remaps[] = {
   { {VK_LCONTROL, VK_RMENU, 'J', 0},            {L'=', 0} },
   { {VK_LCONTROL, VK_RMENU, VK_LSHIFT, 'H', 0}, {L'\\', 0} },
   { {VK_LCONTROL, VK_RMENU, 'H', 0},            {L'/', 0} },
   { {VK_LCONTROL, VK_RMENU, 'Z', 0},            {L'|', 0} },
   { {VK_LCONTROL, VK_RMENU, VK_LSHIFT, 'K', 0}, {L'-', 0} },
   { {VK_LCONTROL, VK_RMENU, 'K', 0},            {L'_', 0} },
   { {VK_LCONTROL, VK_RMENU, 'L', 0},            {L'?', 0} },
   { {VK_LCONTROL, VK_RMENU, 'N', 0},            {L'%', 0} },
   { {VK_LCONTROL, VK_RMENU, VK_OEM_1, 0},       {L'!', 0} },
   { {VK_LCONTROL, VK_RMENU, 'B', 0},            {L'~', L' ', L'/', 0} },
   { {VK_LCONTROL, VK_RMENU, 'A', 0},            {L'$', 0} },
   { {VK_LCONTROL, VK_RMENU, 'S', 0},            {L'0', 0} },
   { {VK_LCONTROL, VK_RMENU, 'D', 0},            {L'$', 0} },
   { {VK_LCONTROL, VK_RMENU, 'X', 0},            {L'*', 0} },
   { {VK_LCONTROL, VK_RMENU, 'F', 0},            {L'&', 0} },
   { {VK_LCONTROL, VK_RMENU, 'G', 0},            {L'#', 0} },
   { {VK_LCONTROL, VK_RMENU, 'I', 0},            {L'-', 0} },
   { {VK_LCONTROL, VK_RMENU, 'U', 0},            {L'+', 0} },
   { {VK_LCONTROL, VK_RMENU, VK_LSHIFT, 'O', 0}, {L'|', 0} },
   { {VK_LCONTROL, VK_RMENU, 'O', 0},            {L'*', 0} },
   { {VK_LCONTROL, VK_RMENU, VK_LSHIFT, 'P', 0}, {L'|', 0} },
   { {VK_LCONTROL, VK_RMENU, 'P', 0},            {L'/', 0} },
   { {VK_LCONTROL, VK_RMENU, VK_OEM_PERIOD, 0},  {L'-', L'>', 0} },
   { {VK_LCONTROL, VK_RMENU, VK_OEM_COMMA, 0},   {L'+', 0} },
   { {VK_LCONTROL, VK_RMENU, '9', 0},            {L'{', 0} },
   { {VK_LCONTROL, VK_RMENU, '0', 0},            {L'}', 0} },
   { {VK_ESCAPE, '9', 0},                        {L'[', 0} },
   { {VK_ESCAPE, '0', 0},                        {L']', 0} },
   { {VK_RCONTROL, '9', 0},                      {L'<', 0} },
   { {VK_RCONTROL, '0', 0},                      {L'>', 0} },
   { {VK_LSHIFT, '9', 0},                        {L'(', 0} },
   { {VK_LSHIFT, '0', 0},                        {L')', 0} },
   { {VK_OEM_1, 0},                              {0}, VK_ESCAPE },
};

HKL keyboard_layout = {0};

static bool try_symbol_remap(BYTE key) {
   for (size_t i = 0; i < count_of(symbol_remaps); i++) {
      KeyRemap *r = &symbol_remaps[i];

      int last = 0;
      while (r->trigger[last + 1]) last += 1;
      if (r->trigger[last] != key) continue;

      bool matched = true;
      if (!r->active) {
         for (int t = 0; t <= last; t += 1) {
            auto ks = key_state[r->trigger[t]];
            printf("input vk=0x%X state is %s\n", r->trigger[t], key_state_to_string(ks));
            if (!(KEY_DOWN == ks || KEY_PRESSED == ks || KEY_RELEASED == ks)) {
               matched = false;
               break;
            }
         }
      }
      if (!matched) continue;

      for (int t = 0; t <= last; t += 1) {
         send_scancode(r->trigger[t], KeyUp);
      }
      flush_inputs();

      if (r->output_vk) {
         auto ks = key_state[r->trigger[last]];
         if (KEY_DOWN == ks || KEY_PRESSED == ks) {
            r->active = true;
            send_scancode(r->output_vk, KeyDown);
         }
         if (KEY_UP == ks || KEY_RELEASED == ks) {
            r->active = false;
            send_scancode(r->output_vk, KeyUp);
         }
         flush_inputs();
         return true;
      }

      keyboard_layout = GetKeyboardLayout(GetWindowThreadProcessId(GetForegroundWindow(), NULL));
      auto last_ks = key_state[r->trigger[last]];
      for (int o = 0; r->output[o]; o += 1) {
         SHORT vs = VkKeyScanExW(r->output[o], keyboard_layout);
         if (vs == -1) continue;

         BYTE vk = LOBYTE(vs);
         BYTE state = HIBYTE(vs);
         bool shift = (state & 1) == 1;
         bool ctrl  = (state & 2) == 2;
         bool altgr = (state & 6) == 6;

         if (!(KEY_RELEASED == last_ks)) {
            r->active = true;
            send_scancode(VK_RSHIFT,   shift           ? KeyDown : KeyUp);
            send_scancode(VK_LSHIFT,   shift           ? KeyDown : KeyUp);
            send_scancode(VK_LCONTROL, (altgr || ctrl) ? KeyDown : KeyUp);
            send_scancode(VK_RMENU,    altgr           ? KeyDown : KeyUp);
            send_scancode(vk, KeyDown);
         } else {
            r->active = false;
            send_scancode(vk, KeyUp);
            if (altgr)         send_scancode(VK_RMENU,    KeyUp);
            if (altgr || ctrl) send_scancode(VK_LCONTROL, KeyUp);
            if (shift)         send_scancode(VK_LSHIFT,   KeyUp);
            if (shift)         send_scancode(VK_RSHIFT,   KeyUp);
         }
      }
      flush_inputs();
      return true;
   }
   return false;
}

bool keyboard_normally(int code, WPARAM wParam, LPARAM lParam) {
   if (code != HC_ACTION) return false;

   KBDLLHOOKSTRUCT *k = (KBDLLHOOKSTRUCT *)lParam;
   BOOL keydown = (wParam == WM_KEYDOWN || wParam == WM_SYSKEYDOWN);
   BOOL keyup   = (wParam == WM_KEYUP || wParam == WM_SYSKEYUP);
   BYTE key = (BYTE)k->vkCode;

   track_key_state(k, wParam);
   defer track_key_state_end(k, wParam);

   if (k->flags & LLKHF_INJECTED) return false;

   return (keyup || keydown) && try_symbol_remap(key);
}

LRESULT CALLBACK keyboard_procedure(int code, WPARAM wParam, LPARAM lParam) {
   auto hook = keyboard_hook;

   switch (get_game()) {
      case GAME_NORMAL:
         if (keyboard_normally(code, wParam, lParam)) return 1;
         return CallNextHookEx(hook, code, wParam, lParam);
      case GAME_DEADLOCK:
         return CallNextHookEx(hook, code, wParam, lParam);
      case GAME_LEAGUE:
      default:
         break;
   }

   if (code == HC_ACTION) {
      KBDLLHOOKSTRUCT *k = (KBDLLHOOKSTRUCT *)lParam;

      BOOL keydown = (wParam == WM_KEYDOWN || wParam == WM_SYSKEYDOWN);
      BOOL keyup = (wParam == WM_KEYUP || wParam == WM_SYSKEYUP);
      auto key = k->vkCode;
      BOOL keydown_before = physical_keydown[key];

      track_key_state(k, wParam);
      defer track_key_state_end(k, wParam);

      if (k->flags & LLKHF_INJECTED) {
         return CallNextHookEx(hook, code, wParam, lParam);
      }

      if (key == VK_CAPSLOCK && keydown_before && keydown) return 1;

      if (keydown_before && keydown) {
         return CallNextHookEx(hook, code, wParam, lParam);
      }

      if (key == 'C') {
         if (keydown) {
            send_scancode_champion_only_down('C');
            send_scancode('C', KeyDown);
            flush_inputs();
            return 1;
         }
         if (keyup) {
            send_scancode('C', KeyUp);
            send_scancode_champion_only_up('C');
            flush_inputs();
            return 1;
         }
      }

      if (key == VK_CAPSLOCK && (keydown || keyup)) {
         send_scancode(VK_LCONTROL, keydown ? KeyDown : KeyUp);
         flush_inputs();
         return 1;
      }

      if (key == 'S') {
         static bool s_combo = false;

         if (keydown && (physical_keydown[VK_LCONTROL] || physical_keydown[VK_CAPSLOCK])) {
            s_combo = true;
            send_scancode(VK_LCONTROL, KeyUp);
            send_scancode('L', logical_keydown['L'] ? KeyUp : KeyDown);
            flush_inputs();
            return 1;
         }

         if (keyup && s_combo) {
            s_combo = false;
            return 1;
         }

         if (keydown) send_scancode_champion_only_down('S');
         send_scancode('S', KeyDown);
         send_scancode('S', KeyUp);
         if (keyup) send_scancode_champion_only_up('S');
         flush_inputs();
         return 1;
      }

      static bool flip_abilities_champion_only_default = false;
      if (key == VK_F5 && keyup) {
         flip_abilities_champion_only_default = !flip_abilities_champion_only_default;
         release_all_logical_keys();
         MessageBeep(MB_OK);
         return 1;
      }

      static const char abilities[] = {'Q', 'W', 'E', 'R'};
      bool champion_only = flip_abilities_champion_only_default ? physical_keydown[VK_LSHIFT] : !physical_keydown[VK_LSHIFT];
      for (int i = 0; i < count_of(abilities); i++) {
         WORD ability_key = abilities[i];
         if (key != ability_key) continue;

         if (keydown) {
            if (champion_only) send_scancode_champion_only_down(ability_key);
            send_scancode(ability_key, KeyDown);
            flush_inputs();
            return 1;
         }
         if (keyup) {
            send_scancode(ability_key, KeyUp);
            send_scancode_champion_only_up(ability_key);
            flush_inputs();
            return 1;
         }
      }
   }

   return CallNextHookEx(hook, code, wParam, lParam);
}

void hooks_on(void) {
   if (keyboard_hook == nullptr) {
      keyboard_hook = SetWindowsHookEx(WH_KEYBOARD_LL, keyboard_procedure, curresnt_instance, 0);
   }
   if (mouse_hook == nullptr) {
      mouse_hook = SetWindowsHookEx(WH_MOUSE_LL, mouse_procedure, curresnt_instance, 0);
   }
   printf("Hooks on.\n");
}

void hooks_off(void) {
   if (keyboard_hook) {
      UnhookWindowsHookEx(keyboard_hook);
      keyboard_hook = nullptr;
   }
   if (mouse_hook) {
      UnhookWindowsHookEx(mouse_hook);
      mouse_hook = nullptr;
   }
   printf("Hooks off.\n");
   release_all_logical_keys();
}

static void update_game(void) {
   Game before = get_game();
   Game now = detect_game();
   InterlockedExchange(&current_game, now);

   if (now != before) {
      printf("%s -> %s\n", game_names[before], game_names[now]);
      release_all_logical_keys();
   }
}

void CALLBACK foreground_changed(HWINEVENTHOOK, DWORD, HWND, LONG, LONG, DWORD, DWORD) {
   update_game();
}

static void CALLBACK game_timer(HWND, UINT, UINT_PTR, DWORD) {
   update_game();
}

int WINAPI WinMain(HINSTANCE hInst, HINSTANCE, LPSTR, int) {
   curresnt_instance = hInst;

   if (0 == DEBUGGING) {
      FreeConsole();
   } else {
      AllocConsole();
      freopen("CONOUT$", "w", stdout);
      setvbuf(stdout, NULL, _IONBF, 0);
   }

   CreateMutexA(NULL, FALSE, "LeagueRemapsSingleton");
   if (GetLastError() == ERROR_ALREADY_EXISTS) {
      printf("Executable Already started\n");
      exit(0);
   }

   for (int vk = 0; vk < count_of(scan_codes); vk++) {
      scan_codes[vk] = MapVirtualKey(vk, MAPVK_VK_TO_VSC);
   }

#if MULTITHREAD == 1
   init_input_sender();
#endif

   hooks_on();
   SetWinEventHook(EVENT_SYSTEM_FOREGROUND, EVENT_SYSTEM_FOREGROUND, NULL, foreground_changed, 0, 0, WINEVENT_OUTOFCONTEXT);

   update_game();
   SetTimer(NULL, 0, 100, game_timer);

   MSG msg;
   while (GetMessage(&msg, NULL, 0, 0)) {
      TranslateMessage(&msg);
      DispatchMessage(&msg);
   }

   hooks_off();
   return 0;
}
