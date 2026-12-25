// One 精灵 of the 2014 bag's row, as the 2014 奥奇指引 book shows it (aoqiguide2.swf image 320): an
// orange ball with the 精灵's head, its level on a white badge (lv / number), the yellow 出阵 tag of
// the 精灵 in the formation (战术), its name and health in white with a dark edge, and a red health bar; the chosen one
// has a bright yellow ring (image 93).
package mmo.petpackage2014
{
   import flash.display.GradientType;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.peticon.PetIconType;

   public class PetBall extends Sprite
   {
      public static const R:int = 46;

      public var info:PetBriefInfo;
      private var ring:Shape = new Shape();
      private var head:Sprite = new Sprite();

      public function PetBall(info:PetBriefInfo, follows:Boolean, inTeam:Boolean)
      {
         super();
         this.info = info;
         buttonMode = true;
         mouseChildren = false;
         var m:Matrix = new Matrix();
         m.createGradientBox(R * 2.4, R * 2.4, 0, -R * 1.1, -R * 1.3);
         graphics.lineStyle(3, Art.RING);
         graphics.beginGradientFill(GradientType.RADIAL, [Art.BALL_LIGHT, Art.BALL, Art.BALL_DARK], [1, 1, 1], [0, 150, 255], m);
         graphics.drawCircle(0, 0, R);
         graphics.endFill();
         addChild(this.ring);
         // the head, in the upper half of the ball
         var mask:Shape = new Shape();
         mask.graphics.beginFill(0);
         mask.graphics.drawCircle(0, 0, R - 3);
         mask.graphics.endFill();
         addChild(mask);
         this.head.mask = mask;
         addChild(this.head);
         Art.petIcon(this.head, info.faceId, PetIconType.FIGHT, 0, -14, 0.85);
         // level badge
         var badge:Sprite = new Sprite();
         badge.graphics.lineStyle(2, 0x9A9A8A);
         badge.graphics.beginFill(0xF4F4EE);
         badge.graphics.drawCircle(0, 0, 14);
         badge.graphics.endFill();
         var lv:TextField = Art.centered("lv", 10, 0x333333, 28, true);
         lv.x = -14;
         lv.y = -14;
         badge.addChild(lv);
         var n:TextField = Art.centered(String(info.level), 12, 0x111111, 28, true, 0xFFFFFF);
         n.x = -14;
         n.y = -3;
         badge.addChild(n);
         badge.x = -R + 16;
         badge.y = -R + 22;
         addChild(badge);
         // 出阵: the 精灵 is in the current formation (战术), and goes into battle
         var tag:Sprite = new Sprite();
         tag.visible = inTeam;
         Art.box(tag.graphics, 0, 0, 18, 40, 10, 0xFFE46A, 0xF3B21E, 0xB07A10, 1.5);
         var t1:TextField = Art.centered("出", 12, 0x7A3A00, 18, true);
         t1.y = 2;
         tag.addChild(t1);
         var t2:TextField = Art.centered("阵", 12, 0x7A3A00, 18, true);
         t2.y = 19;
         tag.addChild(t2);
         tag.x = R - 12;
         tag.y = -R + 4;
         addChild(tag);
         if(follows)
         {
            var f:TextField = Art.centered("跟随", 10, 0xFFFFFF, 36, true, 0x2A7A00);
            f.x = -R + 2;
            f.y = R - 40;
            addChild(f);
         }
         var name:TextField = Art.centered(info.nameAuto, 12, 0xFFFFFF, R * 2, true, 0x3A1A00);
         name.x = -R;
         name.y = 2;
         addChild(name);
         var hp:TextField = Art.centered(int(Math.min(info.curHp, info.maxHp)) + "/" + int(info.maxHp), 11, 0xFFFFFF, R * 2, false, 0x3A1A00);
         hp.x = -R;
         hp.y = 17;
         addChild(hp);
         var bar:Shape = new Shape();
         bar.graphics.beginFill(0x5A1A00);
         bar.graphics.drawRoundRect(-32, 34, 64, 7, 6, 6);
         bar.graphics.endFill();
         var part:Number = info.maxHp > 0 ? Math.max(0, Math.min(1, info.curHp / info.maxHp)) : 1;
         bar.graphics.beginFill(Art.HP_RED);
         bar.graphics.drawRoundRect(-31, 35, 62 * part, 5, 5, 5);
         bar.graphics.endFill();
         addChild(bar);
      }

      public function set chosen(v:Boolean) : void
      {
         this.ring.graphics.clear();
         if(v)
         {
            this.ring.graphics.lineStyle(5, 0xFFF200);
            this.ring.graphics.drawCircle(0, 0, R + 2);
            this.filters = [new GlowFilter(0xFFF6A0, 0.9, 10, 10, 2)];
         }
         else
         {
            this.filters = [];
         }
      }
   }
}
