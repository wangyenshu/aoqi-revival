// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.tips.ITips;
   import mmo.loader.scheduler.ResScheduler;
   
   public class BattleBackgroundTips extends Sprite implements ITips
   {
      
      private static const URL_PRE:String = "battlebackground/bg_";
      
      private static const CLS_PRE:String = "mmo.battle.Background_";
      
      private var _res:Sprite;
      
      public function BattleBackgroundTips()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         var id:String;
         var sp:Sprite = null;
         var params:Object = param1;
         var res:Sprite = param2;
         this._res = res;
         this.addChild(this._res);
         id = params["id"];
         DisplayUtil.clearContainer(this._res["spStyle"]);
         sp = new Sprite();
         this._res["spStyle"].addChild(sp);
         ResScheduler.getTempResource(URL_PRE + id,function(param1:Sprite, param2:ApplicationDomain):void
         {
            if(sp != null)
            {
               sp.addChild(param1);
            }
         },CLS_PRE + id);
      }
   }
}

