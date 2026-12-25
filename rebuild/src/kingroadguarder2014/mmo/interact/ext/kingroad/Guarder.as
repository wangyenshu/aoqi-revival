// REBUILT: interactext/kingroadguarder (mmo.interact.ext.kingroad.Guarder), the scene script the 2014
// configuration gives the scenes of 王者之路's seven guards (森林 撒古特, 末日山 爆甲吉斯, 蓝龙湾 蓝波蒂,
// 沙之城 怨毒灵宝, 卡雅 卡雅公主, 冰雪方舟 寒冰骑士, 落星草原 暗影所罗). The CDN keeps only an empty
// copy of 2019. RECONSTRUCTED: the guard stands in its scene, its big picture on a pedestal of light,
// "守护者 <name>" under it (and 已战胜 once beaten); a click opens its 挑战 panel (普通挑战 / 精英挑战)
// of the 王者之路 service, which fights it (2_29_1). Where it stands: the first place of a few where a
// player can walk (the scene's walk grid), so that it is not in the middle of the scene's own things.
package mmo.interact.ext.kingroad
{
   import flash.display.DisplayObject;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import mmo.common.utils.tips.TipsManager;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interact.IInteract;
   import mmo.interfaces.interact.InteractEvent;
   import mmo.interfaces.kingroad.IKingRoadService;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.play.scene.SceneManager;

   public class Guarder extends EventDispatcher implements IInteract
   {
      // scene → [guard, its 精灵, its name]
      private static const GUARDS:Object = {
         "forest": [1, 61, "撒古特"], "doomsdaymountain": [2, 64, "爆甲吉斯"], "bluedragonbay": [3, 67, "蓝波蒂"],
         "sandcity": [4, 70, "怨毒灵宝"], "kaya": [5, 73, "卡雅公主"], "iceark": [6, 106, "寒冰骑士"],
         "fallingstargrass": [7, 322, "暗影所罗"]};

      // the places tried, in the scene's coordinates
      private static const PLACES:Array = [[760, 300], [200, 300], [480, 260], [700, 400], [260, 420], [480, 420]];

      private var holder:Sprite;
      private var id:int;

      public function Guarder()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InteractEvent(InteractEvent.INITED));
         try
         {
            var info:Object = SceneManager.getInstance().loadedSceneInfo;
            var g:Array = GUARDS[String(info.sceneName)] as Array;
            if(g == null)
            {
               return;
            }
            this.id = int(g[0]);
            this.place(info.scene, int(g[1]), String(g[2]));
         }
         catch(e:Error)
         {
         }
      }

      private function place(scene:Object, raceId:int, name:String) : void
      {
         var at:Array = PLACES[0];
         for each(var p:Array in PLACES)
         {
            try
            {
               if(scene.arridable(p[0], p[1]))
               {
                  at = p;
                  break;
               }
            }
            catch(e:Error)
            {
            }
         }
         this.holder = new Sprite();
         this.holder.x = at[0];
         this.holder.y = at[1];
         this.holder.buttonMode = true;
         this.holder.mouseChildren = false;
         // the pedestal of light
         var ring:Shape = new Shape();
         ring.graphics.beginFill(0xFFE680, 0.35);
         ring.graphics.drawEllipse(-46, -14, 92, 28);
         ring.graphics.endFill();
         ring.graphics.lineStyle(2, 0xFFF2B0, 0.9);
         ring.graphics.drawEllipse(-40, -11, 80, 22);
         this.holder.addChild(ring);
         var pic:Sprite = new Sprite();
         this.holder.addChild(pic);
         var self:Guarder = this;
         ServiceContainer.tryGetService(IPetIcon, function(svc:*, ... rest):void
         {
            try
            {
               var icon:DisplayObject = (svc as IPetIcon).getPetIcon(raceId, PetIconType.LARGE, 0, 0, true, true);
               if(icon != null)
               {
                  pic.addChild(icon);
                  self.fit(pic);
               }
            }
            catch(e:Error)
            {
            }
         });
         var label:TextField = new TextField();
         label.selectable = false;
         label.mouseEnabled = false;
         label.autoSize = TextFieldAutoSize.CENTER;
         label.defaultTextFormat = new TextFormat("_sans", 13, 0xFFF2A0, true, null, null, null, null, "center");
         label.text = "守护者 " + name;
         label.filters = [new GlowFilter(0x6A2A00, 1, 3, 3, 6)];
         label.width = 140;
         label.x = -70;
         label.y = 14;
         label.name = "label";
         this.holder.addChild(label);
         TipsManager.getInstance().addTips(this.holder, "王者之路的守护者：" + name);
         this.holder.addEventListener(MouseEvent.CLICK, this.onClick);
         scene.container.addChild(this.holder);
         this.showBeaten(label);
      }

      // the picture over its feet, about 110 high (the pictures come in their own sizes, a while later)
      private function fit(pic:Sprite) : void
      {
         var tries:int = 0;
         var self:Guarder = this;
         var step:Function = function(e:* = null):void
         {
            var h:Number = pic.height;
            if(h < 10 && tries++ < 100)
            {
               return;
            }
            pic.removeEventListener("enterFrame", step);
            if(h < 10)
            {
               return;
            }
            var k:Number = 110 / h;
            pic.scaleX = pic.scaleY = k;
            var b:* = pic.getBounds(self.holder);
            pic.x -= b.x + b.width / 2;
            pic.y -= b.y + b.height - 4;
         };
         pic.addEventListener("enterFrame", step);
      }

      private function showBeaten(label:TextField) : void
      {
         var on:Function = function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener("2_29_0", on);
            if(int(e.params.n) >= id && label != null)
            {
               label.appendText("（已战胜）");
            }
         };
         SocketClient.instance.addEventListener("2_29_0", on);
         SocketClient.instance.sendXtMessage("PJXExtension", "2_29_0", {});
      }

      private function onClick(e:MouseEvent) : void
      {
         var self:Guarder = this;
         ServiceContainer.tryGetService(IKingRoadService, function(svc:*, ... rest):void
         {
            try
            {
               Object(svc).showGuardChallenge(self.id);
            }
            catch(err:Error)
            {
               (svc as IKingRoadService).showKingRoadMap(1);
            }
         });
      }

      public function dispose() : void
      {
         if(this.holder != null)
         {
            this.holder.removeEventListener(MouseEvent.CLICK, this.onClick);
            TipsManager.getInstance().removeTips(this.holder);
            if(this.holder.parent != null)
            {
               this.holder.parent.removeChild(this.holder);
            }
            this.holder = null;
         }
      }
   }
}
