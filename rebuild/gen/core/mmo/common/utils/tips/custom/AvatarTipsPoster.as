// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.tips.ITips;
   import mmo.loader.scheduler.ResScheduler;
   
   public class AvatarTipsPoster extends Sprite implements ITips
   {
      
      private static const URL_PRE:String = "usercard/poster/poster_";
      
      private static const CLS_PRE:String = "mmo.usercard.Poster_";
      
      private var _res:Sprite;
      
      public function AvatarTipsPoster()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         var posterId:String;
         var spPoster:Sprite = null;
         var params:Object = param1;
         var res:Sprite = param2;
         this._res = res;
         this.addChild(this._res);
         posterId = params["posterId"];
         DisplayUtil.clearContainer(this._res["spPoster"]);
         spPoster = new Sprite();
         this._res["spPoster"].addChild(spPoster);
         ResScheduler.getTempResource(URL_PRE + posterId,function(param1:Sprite, param2:ApplicationDomain):void
         {
            if(spPoster != null)
            {
               spPoster.addChild(param1);
            }
         },CLS_PRE + posterId);
      }
   }
}

