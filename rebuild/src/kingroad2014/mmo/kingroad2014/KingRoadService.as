// REBUILT: the 2014 王者之路 (IKingRoadService). Its module is lost; its pictures survive (kingroad/
// kingroadservice_res.swf, uploaded 2014-08-07): the map of three pages (王者之路, 七宝神殿, 飞龙圣殿)
// with the guards in their states (shadow, waiting, WIN, elite in flames, elite WIN), the 挑战 panel
// (普通挑战 / 精英挑战), the treasure box and its tip, the 每日升级 panel and its confirmation, the
// panels that send the player on to 七宝神殿 and 飞龙圣殿. This service shows them and plays them as
// their parts' names say (guard1–7, mcBoss_0–5, btnOrdinary, btnElite, spKo_0–6 …); the progress and
// the fights are the server's (2_29_*, server/src/game/sfs2014/kingroad.ts). The pages of 七宝神殿 and
// 飞龙圣殿 work as the 2015 module of the same pictures does (kingroad/kingroadservice.swf of 2015-05:
// SevenTreasure, PterosaurPalace, TempleGuardPanel, PterosaurGuardPanel): their six guards (8–13: 千鸟丸,
// 功夫熊猫, 芙拉洛, 雷克萨, 光明狮王, 幽冥灵主 by mcBoss_0–5, the order of GuarderConfig.SEVEN_TREASURE_BOSS_DATAS;
// 14–19 the seals' guards) show their GuardPanel_res when the mouse is on them, with GO to their 道 (七宝
// 神殿 at its door, "fromdao<n>") or to 飞龙圣殿; they are fought there, in any order, and the crystals
// light as they fall (mcCrystal_0–5, mcNumCur). RECONSTRUCTED: the rest, from the parts' names and
// pictures.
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
   import mmo.util.component.artnumber.ArtNumberManager;
   import flash.geom.Point;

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

      /** 1–7 the guards of 王者之路 (beaten in order), 8–13 the 道 of 七宝神殿, 14–19 飞龙圣殿's seals. */
      public function isChallenge(param1:int) : Boolean
      {
         if(this.info == null)
         {
            return false;
         }
         return param1 <= 7 ? int(this.info.n) >= param1 : this.beaten().indexOf(param1) != -1;
      }

      public function setChallengeSuc(param1:int) : void
      {
         if(this.info == null)
         {
            return;
         }
         if(param1 <= 7)
         {
            if(int(this.info.n) < param1)
            {
               this.info.n = param1;
            }
         }
         else if(this.beaten().indexOf(param1) == -1)
         {
            this.beaten().push(param1);
         }
      }

      public function checkIsPassAllDao(param1:Boolean = false) : Boolean
      {
         return this.allBeaten(8, 13);
      }

      private function beaten() : Array
      {
         if(this.info.b == null)
         {
            this.info.b = [];
         }
         return this.info.b as Array;
      }

      private function allBeaten(from:int, to:int) : Boolean
      {
         for(var id:int = from; id <= to; id++)
         {
            if(!this.isChallenge(id))
            {
               return false;
            }
         }
         return this.info != null;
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
         return param1 <= 1 ? this.isFinish7boss() : (param1 == 2 ? this.allBeaten(8, 13) : this.allBeaten(14, 19));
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
         var g:Object = this.guard(Math.min(19, Math.max(1, id)));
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
            if(p > 1 && int(info.n) < 7)
            {
               NewDialog.showMessage("通关王者之路即可开启" + (p == 2 ? "七宝神殿" : "飞龙圣殿") + "！");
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
               if(d != null && d.name.indexOf("sp") == 0 && d.name != "spSword")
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
         this.hideGuardTip();
         if(this.page > 1)
         {
            this.drawTemplePage(box, n);
            return;
         }
         var first:int = 1;
         var count:int = 7;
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
         var id:int = int(nm.substr(5));
         if(id > int(this.info.n) + 1)
         {
            NewDialog.showMessage("先打败前面的守护者吧！");
            return;
         }
         this.showChallenge(id);
      }

      // ───────────── 七宝神殿 and 飞龙圣殿: the six guards, their crystals, GO ─────────────

      private var guardTip:Sprite;
      private var guardTipId:int;

      /** Page 2 or 3 (SevenTreasure / PterosaurPalace of 2015): mcBoss_i frame 3 beaten, 2 not;
       *  mcCrystal_i lit (2) for a guard beaten; mcNumCur the count (frame count + 1) of mcNumTotal 6. */
      private function drawTemplePage(box:MovieClip, n:int) : void
      {
         var first:int = this.page == 2 ? 8 : 14;
         var light:MovieClip = box.getChildByName("mcMainLight") as MovieClip;
         if(light != null)
         {
            light.gotoAndStop(1);
            light.mouseEnabled = false;
            light.mouseChildren = false;
         }
         var won:int = 0;
         for(var i:int = 0; i < 6; i++)
         {
            var beat:Boolean = this.isChallenge(first + i);
            won += beat ? 1 : 0;
            var mc:MovieClip = box.getChildByName("mcBoss_" + i) as MovieClip;
            if(mc != null)
            {
               mc.gotoAndStop(beat ? 3 : 2);
               mc.buttonMode = true;
               mc.mouseChildren = false;
               mc.removeEventListener(MouseEvent.ROLL_OVER, this.onTempleGuard);
               mc.removeEventListener(MouseEvent.CLICK, this.onTempleGuard);
               mc.removeEventListener(MouseEvent.ROLL_OUT, this.onTempleGuardOut);
               mc.addEventListener(MouseEvent.ROLL_OVER, this.onTempleGuard);
               mc.addEventListener(MouseEvent.CLICK, this.onTempleGuard);
               mc.addEventListener(MouseEvent.ROLL_OUT, this.onTempleGuardOut);
            }
            var crystalBox:DisplayObjectContainer = this.page == 2 || light == null ? box : light;
            var crystal:MovieClip = crystalBox.getChildByName("mcCrystal_" + i) as MovieClip;
            if(crystal != null)
            {
               crystal.gotoAndStop(beat ? 2 : 1);
            }
         }
         var cur:MovieClip = box.getChildByName("mcNumCur") as MovieClip;
         if(cur != null)
         {
            cur.gotoAndStop(won + 1);
         }
         var total:MovieClip = box.getChildByName("mcNumTotal") as MovieClip;
         if(total != null)
         {
            total.gotoAndStop(7);
         }
         for each(var tipName:String in ["spSevenTip", "spPterosaurTip"])
         {
            var tip:DisplayObject = box.getChildByName(tipName);
            if(tip != null)
            {
               tip.visible = n < 7;
            }
         }
         // 七宝神殿's sword: on to 飞龙圣殿 (GoPterosaur_res)
         var sword:Sprite = box.getChildByName("spSword") as Sprite;
         if(sword != null && this.page == 2)
         {
            sword.buttonMode = true;
            sword.mouseEnabled = true;
            sword.removeEventListener(MouseEvent.CLICK, this.onSword);
            sword.addEventListener(MouseEvent.CLICK, this.onSword);
         }
      }

      private function onSword(e:MouseEvent) : void
      {
         this.popup("GoPterosaur_res", function(mc:MovieClip, done:Function):void
         {
            hook(mc, "btnOk", function():void
            {
               done();
               close();
               SceneManager.getInstance().loadScene("dragonsquare");
            });
         });
      }

      private function onTempleGuard(e:MouseEvent) : void
      {
         var nm:String = (e.currentTarget as DisplayObject).name;
         var id:int = (this.page == 2 ? 8 : 14) + int(nm.substr(7));
         var at:Point = this.panel.globalToLocal(new Point(e.stageX, e.stageY));
         this.showGuardTip(id, at.x, at.y);
      }

      private function onTempleGuardOut(e:MouseEvent) : void
      {
         // kept while the mouse goes onto the panel itself (its GO)
         if(this.guardTip != null && this.guardTip.stage != null && this.guardTip.hitTestPoint(e.stageX, e.stageY, true))
         {
            return;
         }
         this.hideGuardTip();
      }

      private function hideGuardTip() : void
      {
         if(this.guardTip != null)
         {
            this.guardTip.visible = false;
         }
      }

      /** GuardPanel_res (GuardPanel / TempleGuardPanel / PterosaurGuardPanel of 2015): the guard's name,
       *  picture and page of the dictionary (mcTip frame 1), its power (mc0–mc4), KO when beaten, GO
       *  once 王者之路 is passed. */
      private function showGuardTip(id:int, x:Number, y:Number) : void
      {
         var g:Object = this.guard(id);
         if(g == null || this.panel == null)
         {
            return;
         }
         var self:KingRoadService = this;
         var place:Function = function():void
         {
            guardTip.x = x - 11 > 570 ? x - 325 : x - 11;
            guardTip.y = Math.min(y - 23, 230);
            guardTip.visible = true;
            if(guardTip.parent != panel)
            {
               panel.addChild(guardTip);
            }
         };
         if(this.guardTip != null && this.guardTipId == id)
         {
            place();
            return;
         }
         ResScheduler.getResource(RES, function(mc:MovieClip):void
         {
            if(mc == null || self.panel == null)
            {
               return;
            }
            if(self.guardTip != null && self.guardTip.parent != null)
            {
               self.guardTip.parent.removeChild(self.guardTip);
            }
            self.guardTip = new Sprite();
            self.guardTip.addChild(mc);
            self.guardTipId = id;
            self.guardTip.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
            {
               hideGuardTip();
            });
            setText(mc, "txtName", g.nm);
            var holder:Sprite = mc.getChildByName("petContainer") as Sprite;
            if(holder != null)
            {
               petIcon(holder, int(g.ri), PetIconType.LARGE);
            }
            var tip:MovieClip = mc.getChildByName("mcTip") as MovieClip;
            if(tip != null)
            {
               tip.gotoAndStop(1);
               showDictionary(tip, int(g.ri));
            }
            var digits:Array = [];
            for(var k:int = 0; k < 5; k++)
            {
               var dm:MovieClip = mc.getChildByName("mc" + k) as MovieClip;
               if(dm != null)
               {
                  digits.push(dm);
               }
            }
            try
            {
               ArtNumberManager.setNumber(digits, int(g.pn));
            }
            catch(err:Error)
            {
            }
            var ko:DisplayObject = mc.getChildByName("spKo");
            if(ko != null)
            {
               ko.visible = isChallenge(id);
            }
            var go:InteractiveObject = mc.getChildByName("btnGo") as InteractiveObject;
            if(go != null)
            {
               go.visible = isFinish7boss();
            }
            var ubp:DisplayObject = mc.getChildByName("ubp");
            if(ubp != null)
            {
               ubp.visible = false;
            }
            hook(mc, "btnGo", function():void
            {
               close();
               if(id <= 13)
               {
                  SceneManager.getInstance().loadScene("seventemple", "fromdao" + (id - 7));
               }
               else
               {
                  SceneManager.getInstance().loadScene("dragonsquare");
               }
            });
            place();
         }, CLS + "GuardPanel_res");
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
         this.guardTip = null;
         if(this.panel != null && this.panel.parent != null)
         {
            this.panel.parent.removeChild(this.panel);
         }
         this.panel = null;
         this.map = null;
      }
   }
}
