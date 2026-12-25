// REBUILT: the 2014 王者之路 (IKingRoadService). Its module is lost; its pictures survive (kingroad/
// kingroadservice_res.swf, uploaded 2014-08-07): the map of three pages (王者之路, 七宝神殿, 飞龙圣殿)
// with the guards in their states (shadow, waiting, WIN, elite in flames, elite WIN), the 挑战 panel
// (普通挑战 / 精英挑战), the treasure box and its tip, the 每日升级 panel and its confirmation, the
// panels that send the player on to 七宝神殿 and 圣光宝剑. This service shows them and plays them as
// their parts' names say (guard1–7, mcBoss_0–5, btnOrdinary, btnElite, spKo_0–6 …); the progress and
// the fights are the server's (2_29_*, server/src/game/sfs2014/kingroad.ts). RECONSTRUCTED: what each
// part does, from its name and its pictures.
package mmo.kingroad2014
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import mmo.common.dialog.NewDialog;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.entity.IBattle;
   import mmo.interfaces.battle.events.BattleEvent;
   import mmo.interfaces.battle.service.IBattleService;
   import mmo.interfaces.kingroad.IKingRoadService;
   import mmo.interfaces.kingroad.KingRoadEvent;
   import mmo.interfaces.material.IAmountUpdateService;
   import mmo.interfaces.material.IMaterialGetPanel;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.loader.layer.LayerManager;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;

   public class KingRoadService extends EventDispatcher implements IKingRoadService
   {
      private static const RES:String = "kingroad/kingroadservice_res";
      private static const CLS:String = "mmo.kingroadservice_res.";
      private static const EXT:String = "PJXExtension";

      private var info:Object;
      private var map:MovieClip;
      private var page:int = 1;
      private var panel:Sprite;
      private var pickIndex:int = 0;

      public function KingRoadService()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
         this.initData();
      }

      // ───────────── IKingRoadService ─────────────

      public function get isInitData() : Boolean
      {
         return this.info != null;
      }

      /** The guards' state; the 道 scenes' scripts (interactext/kungfudao …) wait for DATA_INIT. */
      public function initData() : void
      {
         var self:KingRoadService = this;
         this.ask("2_29_0", {}, function(p:Object):void
         {
            info = p;
            self.dispatchEvent(new KingRoadEvent(KingRoadEvent.DATA_INIT, p));
         });
      }

      public function showKingRoadMap(param1:int = 0) : void
      {
         this.ask("2_29_0", {}, function(p:Object):void
         {
            info = p;
            page = param1 > 0 ? param1 : pageOf(int(info.n) + 1);
            openMap();
         });
      }

      public function sceneInit() : void
      {
      }

      /** A guard's 挑战 panel, opened by the guard standing in its scene (interactext/kingroadguarder):
       *  the guards' state is asked first; a guard after the next one says so. */
      public function showGuardChallenge(id:int) : void
      {
         this.ask("2_29_0", {}, function(p:Object):void
         {
            info = p;
            if(id > int(info.n) + 1)
            {
               NewDialog.showMessage("先打败前面的守护者吧！");
               return;
            }
            showChallenge(id);
         });
      }

      public function get guardNameArray() : Array
      {
         var out:Array = [];
         for each(var g:Object in this.guards())
         {
            out.push(g.nm);
         }
         return out;
      }

      public function isFinish7boss() : Boolean
      {
         return this.info != null && int(this.info.n) >= 7;
      }

      public function isChallenge(param1:int) : Boolean
      {
         return this.info != null && int(this.info.n) >= param1;
      }

      public function setChallengeSuc(param1:int) : void
      {
         if(this.info != null && int(this.info.n) < param1)
         {
            this.info.n = param1;
         }
      }

      public function checkIsPassAllDao(param1:Boolean = false) : Boolean
      {
         return this.info != null && int(this.info.n) >= 14;
      }

      public function getCurGuarderId() : int
      {
         return this.info == null ? 1 : int(this.info.n) + 1;
      }

      public function get curChallengeType() : int
      {
         return 1;
      }

      public function isPassAllFight(param1:int) : Boolean
      {
         return this.info != null && int(this.info.n) >= [0, 7, 14, 21][Math.max(0, Math.min(3, param1))];
      }

      public function getGuarderRaceId(param1:int) : int
      {
         var g:Object = this.guard(param1);
         return g == null ? 0 : int(g.ri);
      }

      public function getChallengeTypeById(param1:int) : int
      {
         return this.info != null && (this.info.e as Array).indexOf(param1) != -1 ? 2 : 1;
      }

      // ───────────── the map ─────────────

      private function guards() : Array
      {
         return this.info == null || this.info.g == null ? [] : this.info.g as Array;
      }

      private function guard(id:int) : Object
      {
         for each(var g:Object in this.guards())
         {
            if(int(g.id) == id)
            {
               return g;
            }
         }
         return null;
      }

      private function pageOf(id:int) : int
      {
         var g:Object = this.guard(Math.min(21, Math.max(1, id)));
         return g == null ? 1 : int(g.pg);
      }

      private function openMap() : void
      {
         ResScheduler.getResource(RES, function(mc:MovieClip):void
         {
            if(mc == null)
            {
               return;
            }
            close();
            map = mc;
            panel = new Sprite();
            panel.addChild(mc);
            centre(panel, mc);
            LayerManager.getBaseApp().addChild(panel);
            hook(mc, "btnClose", function():void
            {
               close();
            });
            hook(mc, "btnHelp", showBoxTip);
            for each(var t:Array in [["mcKingRoad", "btnKingRoad", 1], ["mcSevenTreasure", "btnSevenTreasure", 2], ["mcPterosaur", "btnPterosaur", 3]])
            {
               var tab:MovieClip = mc.getChildByName(t[0]) as MovieClip;
               if(tab != null)
               {
                  hook(tab, t[1], pageClick(t[2]));
               }
            }
            drawPage();
         }, CLS + "Map");
      }

      private function pageClick(p:int) : Function
      {
         return function():void
         {
            var last:int = int(info.n);
            if(p > 1 && last < [0, 0, 7, 14][p])
            {
               NewDialog.showMessage(p == 2 ? "打败王者之路的7位守护者，才能去七宝神殿哦！" : "打败七宝神殿的守护者，才能去飞龙圣殿哦！");
               return;
            }
            page = p;
            drawPage();
         };
      }

      private function drawPage() : void
      {
         var box:MovieClip = this.map.getChildByName("mcMapContainer") as MovieClip;
         if(box == null)
         {
            return;
         }
         box.gotoAndStop(this.page);
         var i:int = 0;
         for each(var t:Array in [["mcKingRoad", 1], ["mcSevenTreasure", 2], ["mcPterosaur", 3]])
         {
            var tab:MovieClip = this.map.getChildByName(t[0]) as MovieClip;
            if(tab != null)
            {
               tab.gotoAndStop(t[1] == this.page ? 2 : 1);
            }
         }
         var n:int = int(this.info.n);
         // the pictures named sp… (tips, the elite backdrop) are not buttons: they must not take the
         // guards' clicks; the elite backdrop and tip show in the elite mode only
         for each(var holder:DisplayObjectContainer in [this.map, box])
         {
            for(var c:int = 0; c < holder.numChildren; c++)
            {
               var d:InteractiveObject = holder.getChildAt(c) as InteractiveObject;
               if(d != null && d.name.indexOf("sp") == 0)
               {
                  d.mouseEnabled = false;
                  if(d is DisplayObjectContainer)
                  {
                     DisplayObjectContainer(d).mouseChildren = false;
                  }
               }
            }
         }
         for each(var en:String in ["spBackgroundElite", "spTipElite", "spEliteTip"])
         {
            var ed:DisplayObject = this.map.getChildByName(en) || box.getChildByName(en);
            if(ed != null)
            {
               ed.visible = this.page == 1 && n >= 7;
            }
         }
         var first:int = [0, 1, 8, 15][this.page];
         var count:int = this.page == 1 ? 7 : 6;
         for(i = 0; i < count; i++)
         {
            var id:int = first + i;
            var mc:MovieClip = box.getChildByName(this.page == 1 ? "guard" + (i + 1) : "mcBoss_" + i) as MovieClip;
            if(mc == null)
            {
               continue;
            }
            var elite:Boolean = this.page == 1 && n >= 7;
            var won:Boolean = n >= id;
            var eliteWon:Boolean = (this.info.e as Array).indexOf(id) != -1;
            // frames: 1 shadow, 2 waiting, 3 WIN, 4 elite, 5 elite WIN
            mc.gotoAndStop(id > n + 1 ? 1 : (elite ? (eliteWon ? 5 : 4) : (won ? 3 : 2)));
            mc.buttonMode = id <= n + 1;
            mc.mouseChildren = false;
            mc.removeEventListener(MouseEvent.CLICK, this.onGuard);
            mc.addEventListener(MouseEvent.CLICK, this.onGuard);
         }
         // the page's last guard (圣光宝剑 of 七宝神殿, 圣翼飞龙 of 飞龙圣殿): the main light
         var light:MovieClip = box.getChildByName("mcMainLight") as MovieClip;
         if(light != null)
         {
            light.gotoAndStop(n >= first + count ? 2 : 1);
            light.buttonMode = n >= first + count - 1;
            light.removeEventListener(MouseEvent.CLICK, this.onLight);
            light.addEventListener(MouseEvent.CLICK, this.onLight);
         }
         var chest:MovieClip = box.getChildByName("mcBox") as MovieClip;
         if(chest != null)
         {
            chest.gotoAndStop(n >= 7 ? 2 : 1);
            chest.buttonMode = true;
            chest.removeEventListener(MouseEvent.CLICK, this.onBox);
            chest.addEventListener(MouseEvent.CLICK, this.onBox);
         }
         var road:MovieClip = box.getChildByName("movRoad") as MovieClip;
         if(road != null)
         {
            try
            {
               road.gotoAndStop("road" + Math.min(7, Math.max(0, n)));
            }
            catch(e:Error)
            {
            }
         }
      }

      private function onGuard(e:MouseEvent) : void
      {
         var nm:String = (e.currentTarget as DisplayObject).name;
         var id:int = nm.indexOf("guard") == 0 ? int(nm.substr(5)) : [0, 1, 8, 15][this.page] + int(nm.substr(7));
         if(id > int(this.info.n) + 1)
         {
            NewDialog.showMessage("先打败前面的守护者吧！");
            return;
         }
         this.showChallenge(id);
      }

      private function onLight(e:MouseEvent) : void
      {
         var id:int = this.page == 2 ? 14 : 21;
         if(id > int(this.info.n) + 1)
         {
            NewDialog.showMessage("先打败这里的六位守护者吧！");
            return;
         }
         this.showChallenge(id);
      }

      private function onBox(e:MouseEvent) : void
      {
         if(int(this.info.n) >= 7)
         {
            this.showLevelUp();
         }
         else
         {
            this.showBoxTip();
         }
      }

      // ───────────── the challenge panel ─────────────

      private function showChallenge(id:int) : void
      {
         var g:Object = this.guard(id);
         if(g == null)
         {
            return;
         }
         this.popup("ChallengePanel_res", function(mc:MovieClip, done:Function):void
         {
            setText(mc, "txtName", g.nm);
            var icon:Sprite = mc.getChildByName("mcPetIcon") as Sprite;
            if(icon != null)
            {
               petIcon(icon, int(g.ri), PetIconType.LARGE);
            }
            showDictionary(mc.getChildByName("spTip") as MovieClip, int(g.ri));
            number(mc, "spPowerNumCommon", int(g.pn));
            number(mc, "spPowerNumElite", int(g.pe));
            var canElite:Boolean = int(g.pg) == 1 && int(info.n) >= 7;
            // the bubble "每天打败 <guard> 奖励王者之路精灵升1级 GO" (its words hold the art's placeholder
            // 名字名字名字): the guard's name; GO opens the day's 升级; shown with the elite mode
            var bubble:MovieClip = mc.getChildByName("mcBubble") as MovieClip;
            if(bubble != null)
            {
               bubble.visible = canElite;
               replaceWords(bubble, "名字", String(g.nm));
               for(var bi:int = 0; bi < bubble.numChildren; bi++)
               {
                  var bb:InteractiveObject = bubble.getChildAt(bi) as InteractiveObject;
                  if(bb != null && !(bb is TextField))
                  {
                     bb.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
                     {
                        done();
                        showLevelUp();
                     });
                  }
               }
            }
            var elite:InteractiveObject = mc.getChildByName("btnElite") as InteractiveObject;
            if(elite != null)
            {
               elite.alpha = canElite ? 1 : 0.5;
            }
            hook(mc, "btnOrdinary", function():void
            {
               done();
               fightGuard(id, 1);
            });
            hook(mc, "btnElite", function():void
            {
               if(!canElite)
               {
                  NewDialog.showMessage("打败王者之路的全部守护者，才能开启精英挑战哦！");
                  return;
               }
               done();
               fightGuard(id, 2);
            });
         });
      }

      /** The guard's page of the pet dictionary in the 挑战 panel's tip (spTip: movAttribute, movJob,
       *  txtHigh, txtWeight, txtPlace, txtPoint, txtStory; the art holds placeholder words). */
      private function showDictionary(tip:MovieClip, raceId:int) : void
      {
         if(tip == null)
         {
            return;
         }
         var dict:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
         var item:PetDictionaryDataItem = dict == null ? null : dict.getDataItemByRaceId(raceId);
         setText(tip, "txtHigh", item == null ? "" : item.height);
         setText(tip, "txtWeight", item == null ? "" : item.weight);
         setText(tip, "txtPlace", item == null ? "" : item.birthPlace);
         setText(tip, "txtPoint", item == null ? "" : item.favour);
         setText(tip, "txtStory", item == null ? "" : item.desc);
         try
         {
            var att:MovieClip = tip.getChildByName("movAttribute") as MovieClip;
            if(att != null && item != null)
            {
               att.gotoAndStop(Math.max(1, item.attribute1));
            }
            var job:MovieClip = tip.getChildByName("movJob") as MovieClip;
            if(job != null && item != null)
            {
               PetDictionaryDataItem.handleMcJobTypeByDataItem(job, item);
            }
         }
         catch(e:Error)
         {
         }
      }

      private function fightGuard(id:int, ci:int) : void
      {
         var key:int = 0;
         try
         {
            key = (ServiceContainer.getService(IAmountUpdateService) as IAmountUpdateService).getServerMaterialKey();
         }
         catch(e:Error)
         {
         }
         this.ask("2_29_1", {"gi": id, "ci": ci, "c": key}, function(p:Object):void
         {
            info = p;
            if(p.br == null)
            {
               return;
            }
            var battle:IBattle = null;
            try
            {
               battle = (ServiceContainer.getService(IBattleService) as IBattleService).playBattleResult(p.br);
            }
            catch(e:Error)
            {
            }
            var after:Function = function(... rest):void
            {
               if(int(p.win) == 0)
               {
                  try
                  {
                     (ServiceContainer.getService(IMaterialGetPanel) as IMaterialGetPanel).showPanelWithChangeSet(key);
                  }
                  catch(e2:Error)
                  {
                  }
               }
               if(map != null && map.parent != null)
               {
                  page = pageOf(int(info.n) + 1);
                  drawPage();
               }
               if(Boolean(p.first) && int(info.n) == 7)
               {
                  popup("GoTemple_res", null);
               }
               else if(Boolean(p.first) && int(info.n) == 14)
               {
                  popup("GoPterosaur_res", null);
               }
            };
            if(battle != null)
            {
               battle.addEventListener(BattleEvent.ON_BATTLE_DISPOSE, after);
            }
            else
            {
               after();
            }
         });
      }

      // ───────────── the box, its tip and the day's 升级 ─────────────

      private function showBoxTip() : void
      {
         this.popup("BoxTip_res", null);
      }

      private function showLevelUp() : void
      {
         this.popup("LevelUpPanel_res", function(mc:MovieClip, done:Function):void
         {
            var e:Array = info.e as Array;
            for(var i:int = 0; i < 7; i++)
            {
               var ko:DisplayObject = mc.getChildByName("spKo_" + i);
               if(ko != null)
               {
                  ko.visible = e.indexOf(i + 1) != -1;
               }
            }
            var lv:MovieClip = mc.getChildByName("mcLevelNum") as MovieClip;
            if(lv != null)
            {
               lv.visible = false;
            }
            var left:TextField = textAt(mc, int(info.d) == 1 ? "今天已经升级过了" : "可升等级：" + Math.min(7, e.length), 720, 452, 200);
            var holder:Sprite = mc.getChildByName("spPetContainer") as Sprite;
            hook(mc, "btnVipPetHouse", function():void
            {
               var pets:Array = [];
               try
               {
                  pets = (ServiceContainer.getService(IPetDataService) as IPetDataService).getMyPets(0);
               }
               catch(err:Error)
               {
               }
               if(pets.length == 0)
               {
                  return;
               }
               var pet:PetBriefInfo = pets[pickIndex++ % pets.length] as PetBriefInfo;
               if(holder != null)
               {
                  while(holder.numChildren > 0)
                  {
                     holder.removeChildAt(0);
                  }
                  petIcon(holder, pet.faceId, PetIconType.LARGE);
               }
               if(int(info.d) == 1 || e.length == 0)
               {
                  NewDialog.showMessage(e.length == 0 ? "先打败精英守护者吧！" : "每天只有1次升级机会哦，明天再来吧！");
                  return;
               }
               popup("LvlUpConfirmPanel_res", function(c:MovieClip, closeConfirm:Function):void
               {
                  hook(c, "btnOk", function():void
                  {
                     closeConfirm();
                     ask("2_29_5", {"pi": pet.id}, function(r:Object):void
                     {
                        info.d = 1;
                        left.text = "今天已经升级过了";
                        NewDialog.showSucceedMessage(pet.nameAuto + " 升到了 " + r.lv + " 级！");
                     });
                  });
               });
            });
         });
      }

      // ───────────── helpers ─────────────

      private function popup(cls:String, setup:Function) : void
      {
         ResScheduler.getResource(RES, function(mc:MovieClip):void
         {
            if(mc == null)
            {
               return;
            }
            var holder:Sprite = new Sprite();
            var shade:Sprite = new Sprite();
            shade.graphics.beginFill(0, 0.35);
            shade.graphics.drawRect(-2000, -2000, 4000, 4000);
            shade.graphics.endFill();
            holder.addChild(shade);
            holder.addChild(mc);
            centre(holder, mc);
            LayerManager.getBaseApp().addChild(holder);
            var done:Function = function():void
            {
               if(holder.parent != null)
               {
                  holder.parent.removeChild(holder);
               }
            };
            hook(mc, "btnClose", done);
            hook(mc, "btnCancel", done);
            if(setup != null)
            {
               setup(mc, done);
            }
            else
            {
               hook(mc, "btnOk", function():void
               {
                  done();
                  if(cls == "GoTemple_res")
                  {
                     page = 2;
                     drawPage();
                  }
                  else if(cls == "GoPterosaur_res")
                  {
                     page = 3;
                     drawPage();
                  }
               });
            }
         }, CLS + cls);
      }

      /** Puts holder so that mc's drawing is in the middle of the 960×560 stage. */
      private function centre(holder:Sprite, mc:DisplayObject) : void
      {
         var b:Rectangle = mc.getBounds(mc);
         holder.x = int((960 - b.width) / 2 - b.x);
         holder.y = int((560 - b.height) / 2 - b.y);
      }

      private function hook(mc:DisplayObjectContainer, name:String, f:Function) : void
      {
         var b:InteractiveObject = mc.getChildByName(name) as InteractiveObject;
         if(b == null)
         {
            return;
         }
         if(b is Sprite)
         {
            (b as Sprite).buttonMode = true;
         }
         b.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            e.stopPropagation();
            f();
         });
      }

      /** Every text field under mc that holds the words `has` (an art's placeholder) gets s. */
      private function replaceWords(mc:DisplayObjectContainer, has:String, s:String) : void
      {
         for(var i:int = 0; i < mc.numChildren; i++)
         {
            var d:DisplayObject = mc.getChildAt(i);
            var t:TextField = d as TextField;
            if(t != null && t.text.indexOf(has) != -1)
            {
               t.text = s;
            }
            else if(d is DisplayObjectContainer)
            {
               replaceWords(d as DisplayObjectContainer, has, s);
            }
         }
      }

      private function setText(mc:DisplayObjectContainer, name:String, s:String) : void
      {
         var t:TextField = mc.getChildByName(name) as TextField;
         if(t != null)
         {
            t.text = s;
         }
      }

      private function textAt(mc:DisplayObjectContainer, s:String, x:Number, y:Number, w:Number) : TextField
      {
         var t:TextField = new TextField();
         t.defaultTextFormat = new TextFormat("SimSun,宋体,sans-serif", 13, 0xFFF2A8, true);
         t.selectable = false;
         t.mouseEnabled = false;
         t.width = w;
         t.height = 20;
         t.x = x - mc.x;
         t.y = y - mc.y;
         t.text = s;
         t.filters = [new GlowFilter(0x5A2A00, 1, 3, 3, 8)];
         mc.addChild(t);
         return t;
      }

      /** The panel's power digits are a picture of 11111: written over them instead. */
      private function number(mc:DisplayObjectContainer, name:String, n:int) : void
      {
         var d:DisplayObject = mc.getChildByName(name);
         if(d == null)
         {
            return;
         }
         d.visible = false;
         var t:TextField = new TextField();
         t.defaultTextFormat = new TextFormat("Arial", 18, 0xFFF2A8, true);
         t.selectable = false;
         t.mouseEnabled = false;
         t.width = 90;
         t.height = 24;
         t.x = d.x;
         t.y = d.y - 4;
         t.text = String(n);
         t.filters = [new GlowFilter(0x1E3A8A, 1, 3, 3, 8)];
         d.parent.addChild(t);
      }

      private function petIcon(into:Sprite, faceId:int, type:int) : void
      {
         ServiceContainer.tryGetService(IPetIcon, function(svc:*, ... rest):void
         {
            try
            {
               var icon:DisplayObject = (svc as IPetIcon).getPetIcon(faceId, type, 0, 0, true, true);
               if(icon != null)
               {
                  icon.scaleX = icon.scaleY = 0.9;
                  into.addChild(icon);
               }
            }
            catch(e:Error)
            {
            }
         });
      }

      private function ask(cmd:String, params:Object, ok:Function) : void
      {
         var on:Function = function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(cmd, on);
            if(e.params.r != null && int(e.params.r) != 1)
            {
               NewDialog.showFailMessage(["", "", "没有这位守护者", "先打败前面的守护者吧！", "打败王者之路的全部守护者，才能开启精英挑战哦！", "每天只有1次升级机会哦", "先打败精英守护者吧！"][Math.min(6, int(e.params.r))] || "出错了");
               return;
            }
            ok(e.params);
         };
         SocketClient.instance.addEventListener(cmd, on);
         SocketClient.instance.sendXtMessage(EXT, cmd, params);
      }

      private function close() : void
      {
         if(this.panel != null && this.panel.parent != null)
         {
            this.panel.parent.removeChild(this.panel);
         }
         this.panel = null;
         this.map = null;
      }
   }
}
