// REBUILT: IRobotIconService, the 奇奇 at the left end of the 2014 control bar, standing in the VIP
// badge's pot. Its pictures survive (robot/roboticonresource and robot/roboticonresource_vip, copies
// of January 2014): the plain 奇奇 (mmo.robot.icon.Expression<n>) for a player without VIP, the
// winged VIP 奇奇 (VipExpression<n>) for a VIP, each with its still picture (0) and its short
// films (1 EXCITED, 2 WEAR_GLASS, 3 GRIMACE, 5 HAPPY, 7 CUTE … RobotExpressions). The 2014 service is
// lost; the CDN's (robot/roboticonservice, 2026) asks for the later pictures (roboticonresource_vip1,
// _vip3, _vip6, gone from the CDN) and shows nothing. RECONSTRUCTED after the later service: the
// still 奇奇 stands in the control bar's 奇奇 place; it plays one of its films when the player
// comes, now and then while playing, and when the pointer is on it (GRIMACE, "点我了解更多VIP特权！",
// as the later service's rollover); a click opens the VIP handbook (VIP特权).
package mmo.roboticon2014
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import flash.utils.Timer;
   import mmo.common.utils.bubble.BubbleTypes;
   import mmo.common.utils.bubble.BubbleUtil;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.controlbar.IControlBarService;
   import mmo.interfaces.robot.icon.IRobotExpression;
   import mmo.interfaces.robot.icon.IRobotIconService;
   import mmo.interfaces.robot.icon.RobotExpressions;
   import mmo.interfaces.vip.IVipService;
   import mmo.interfaces.viphandbook.IVipHandbookService;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.revival.Trace;

   public class RobotIconService2014 extends EventDispatcher implements IRobotIconService
   {
      private static const FILE:String = "robot/roboticonresource";
      private static const VIP_FILE:String = "robot/roboticonresource_vip";
      private static const CLS:String = "mmo.robot.icon.Expression";
      private static const VIP_CLS:String = "mmo.robot.icon.VipExpression";

      // the films played now and then (the happy ones), and the one on the pointer
      private static const IDLE:Array = [RobotExpressions.EXCITED, RobotExpressions.WEAR_GLASS, RobotExpressions.HAPPY, RobotExpressions.CUTE];
      private static const ROLLOVER:int = RobotExpressions.GRIMACE;

      // the 奇奇's height in the pot, and the middle of the pot's opening (in the holder; the 2012
      // pictures: its feet in the opening)
      private static const HEIGHT:Number = 60;
      private static const POT_MIDDLE:Number = 40;

      private var holder:Sprite;
      private var pic:Sprite = new Sprite();
      private var still:MovieClip;
      private var film:MovieClip;
      private var prefix:String;
      private var timer:Timer;
      private var frame:Rectangle;
      private var showing:Boolean = true;

      public function RobotIconService2014()
      {
         super();
      }

      public function init() : void
      {
         // the control bar and the VIP service may come after this service: asked for when ready
         var self:RobotIconService2014 = this;
         ServiceContainer.tryGetService(IControlBarService, function(bar:*, p:Object):void
         {
            ServiceContainer.tryGetService(IVipService, function(vip:*, p2:Object):void
            {
               try
               {
                  self.holder = (bar as IControlBarService).getQiQiContainer();
                  var isVip:Boolean = vip != null && (vip as IVipService).isVip();
                  self.prefix = isVip ? VIP_CLS : CLS;
                  ResScheduler.getResource(isVip ? VIP_FILE : FILE, function(content:*):void
                  {
                     self.start();
                  }, "", function(e:*):void
                  {
                     Trace.log("奇奇: its pictures could not be loaded");
                  }, null, 6, false, ApplicationDomain.currentDomain);
               }
               catch(e:Error)
               {
                  Trace.log("奇奇: " + e.message);
               }
            });
         });
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      private function make(n:int) : MovieClip
      {
         var name:String = this.prefix + n;
         if(!ApplicationDomain.currentDomain.hasDefinition(name))
         {
            return null;
         }
         var cls:Class = ApplicationDomain.currentDomain.getDefinition(name) as Class;
         return new cls() as MovieClip;
      }

      private function start() : void
      {
         if(this.holder == null)
         {
            return;
         }
         this.still = this.make(0);
         if(this.still == null)
         {
            return;
         }
         this.still.stop();
         this.pic.addChild(this.still);
         // stands over the middle of the pot, its top at the holder's place, scaled to the pot
         this.frame = this.still.getBounds(this.still);
         var k:Number = this.frame.height > 0 ? HEIGHT / this.frame.height : 1;
         this.pic.scaleX = this.pic.scaleY = k;
         this.pic.x = POT_MIDDLE - (this.frame.x + this.frame.width / 2) * k;
         this.pic.y = -this.frame.y * k;
         this.pic.buttonMode = true;
         this.pic.mouseChildren = false;
         this.pic.addEventListener(MouseEvent.CLICK, this.onClick);
         this.pic.addEventListener(MouseEvent.ROLL_OVER, this.onOver);
         this.holder.addChild(this.pic);
         this.holder.visible = this.showing;
         // when the player comes, then now and then
         this.play(RobotExpressions.HAPPY);
         this.timer = new Timer(45000);
         this.timer.addEventListener(TimerEvent.TIMER, this.onTimer);
         this.timer.start();
      }

      private function onTimer(e:TimerEvent) : void
      {
         this.timer.delay = 35000 + Math.random() * 40000;
         if(this.film == null)
         {
            this.play(int(IDLE[int(Math.random() * IDLE.length)]));
         }
      }

      private function onOver(e:MouseEvent) : void
      {
         if(this.film == null)
         {
            this.play(ROLLOVER);
            this.showBubble("点我了解更多VIP特权！");
         }
      }

      // Plays film n once in place of the still 奇奇, then shows the still one again.
      private function play(n:int) : void
      {
         var m:MovieClip = this.make(n);
         if(m == null)
         {
            return;
         }
         this.stopFilm();
         this.film = m;
         this.still.visible = false;
         this.pic.addChild(m);
         m.addEventListener(Event.ENTER_FRAME, this.onFilmFrame);
         m.gotoAndPlay(1);
      }

      private function onFilmFrame(e:Event) : void
      {
         var m:MovieClip = e.currentTarget as MovieClip;
         if(m != null && m.currentFrame >= m.totalFrames)
         {
            this.stopFilm();
         }
      }

      private function stopFilm() : void
      {
         if(this.film != null)
         {
            this.film.removeEventListener(Event.ENTER_FRAME, this.onFilmFrame);
            this.film.stop();
            if(this.film.parent != null)
            {
               this.film.parent.removeChild(this.film);
            }
            this.film = null;
         }
         if(this.still != null)
         {
            this.still.visible = true;
         }
      }

      private function onClick(e:MouseEvent) : void
      {
         this.clickRobotIcon();
      }

      public function clickRobotIcon() : void
      {
         ServiceContainer.tryGetService(IVipHandbookService, function(h:IVipHandbookService, p:Object):void
         {
            h.show();
         });
      }

      // A film another module asks for (the later services' expressions, which name the later
      // pictures): played by its number when the 2014 pictures have it.
      public function showExpression(param1:IRobotExpression, param2:Function = null) : void
      {
         if(param1 != null)
         {
            this.play(param1.expId);
         }
      }

      public function showBubble(param1:String) : void
      {
         if(this.pic.parent == null)
         {
            return;
         }
         try
         {
            BubbleUtil.instance.addBubble(this.pic, [param1], 20, -70, 2, 3, 1, BubbleTypes.RIGHT_TOP);
         }
         catch(e:Error)
         {
         }
      }

      public function showAssistBubble(param1:String, param2:int = 2, param3:Function = null, param4:Function = null) : void
      {
         this.showBubble(param1);
      }

      public function showIcon() : void
      {
         this.showing = true;
         if(this.holder != null)
         {
            this.holder.visible = true;
         }
      }

      public function hideIcon() : void
      {
         this.showing = false;
         if(this.holder != null)
         {
            this.holder.visible = false;
         }
      }
   }
}
