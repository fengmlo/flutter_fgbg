import {
  FlutterPlugin,
  FlutterPluginBinding
} from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/FlutterPlugin';
import EventChannel, { EventSink, StreamHandler } from '@ohos/flutter_ohos/src/main/ets/plugin/common/EventChannel';
import Log from '@ohos/flutter_ohos/src/main/ets/util/Log';
import { AbilityLifecycleCallback, ApplicationStateChangeCallback, UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import AbilityAware from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/ability/AbilityAware';
import {
  AbilityPluginBinding
} from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/ability/AbilityPluginBinding';
import { HashMap } from '@kit.ArkTS';

/** FlutterFgbgPlugin **/
export default class FlutterFgbgPlugin implements FlutterPlugin, StreamHandler, AbilityAware {
  private lifecycleSink: EventSink | null = null
  private abilityMap: HashMap<UIAbility, boolean> = new HashMap()

  constructor() {
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.abilityMap.set(binding.getAbility(), true)
  }

  onDetachedFromAbility(): void {
    this.abilityMap.clear()
  }

  onListen(args: ESObject, events: EventSink): void {
    this.lifecycleSink = events
    Log.d("FlutterFgbgPlugin", "onListen")
  }

  onCancel(args: ESObject): void {
    this.lifecycleSink = null
    Log.d("FlutterFgbgPlugin", "onCancel")
  }

  getUniqueClassName(): string {
    return "FlutterFgbgPlugin"
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    new EventChannel(binding.getBinaryMessenger(), "com.ajinasokan.flutter_fgbg/events").setStreamHandler(this);

    binding.getApplicationContext()
      .getApplicationContext()
      .on("abilityLifecycle", new AbilityLifecycle(this.abilityMap, (type) => {
        this.lifecycleSink?.success(type)
      }))
    Log.d("FlutterFgbgPlugin", "onAttachedToEngine")
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
  }
}


class Callback extends ApplicationStateChangeCallback {
  private callback: (type: String) => void

  constructor(callback: (type: String) => void) {
    super()
    this.callback = callback
  }

  onApplicationForeground(): void {
    this.callback("foreground")
    Log.d("FlutterFgbgPlugin", "foreground")
  }

  onApplicationBackground(): void {
    this.callback("background")
    Log.d("FlutterFgbgPlugin", "background")
  }
}

class AbilityLifecycle extends AbilityLifecycleCallback {
  private abilityMap: HashMap<UIAbility, boolean>
  private callback: (type: String) => void

  constructor(abilityMap: HashMap<UIAbility, boolean>, callback: (type: String) => void) {
    super();
    this.abilityMap = abilityMap
    this.callback = callback
  }

  onAbilityCreate(ability: UIAbility): void {
    this.abilityMap.set(ability, true)
    Log.d("FlutterFgbgPlugin", "onAbilityCreate")
  }

  onWindowStageCreate(ability: UIAbility, windowStage: window.WindowStage): void {
    // Log.d("FlutterFgbgPlugin", "onWindowStageCreate")
  }

  onWindowStageActive(ability: UIAbility, windowStage: window.WindowStage): void {
    // Log.d("FlutterFgbgPlugin", "onWindowStageActive")
  }

  onWindowStageInactive(ability: UIAbility, windowStage: window.WindowStage): void {
    // Log.d("FlutterFgbgPlugin", "onWindowStageInactive")
  }

  onWindowStageDestroy(ability: UIAbility, windowStage: window.WindowStage): void {
    // Log.d("FlutterFgbgPlugin", "onWindowStageDestroy")
  }

  onAbilityDestroy(ability: UIAbility): void {
    this.abilityMap.remove(ability)
    Log.d("FlutterFgbgPlugin", "onAbilityDestroy")
  }

  onAbilityForeground(ability: UIAbility): void {
    this.abilityMap.set(ability, true)
    let result = false
    for (let value of this.abilityMap.values()) {
      if (value) {
        result = true
        break
      }
    }
    if (result) {
      this.callback("foreground")
      Log.d("FlutterFgbgPlugin", "foreground")
    }
    Log.d("FlutterFgbgPlugin", "onAbilityForeground")
  }

  onAbilityBackground(ability: UIAbility): void {
    this.abilityMap.set(ability, false)
    let result = true
    for (let value of this.abilityMap.values()) {
      if (value) {
        result = false
        break
      }
    }
    if (result) {
      this.callback("background")
      Log.d("FlutterFgbgPlugin", "background")
    }
    Log.d("FlutterFgbgPlugin", "onAbilityBackground")
  }

  onAbilityContinue(ability: UIAbility): void {
    // Log.d("FlutterFgbgPlugin", "onAbilityContinue")
  }
}