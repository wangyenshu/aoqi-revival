// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.data
{
   public class UseItemResult
   {
      
      private var _bufferResults:Array;
      
      private var _damageResults:Array;
      
      private var _catchResults:Array;
      
      private var _barrageResults:Array;
      
      private var _petTitleResults:Array;
      
      private var _loadingStyleResults:Array;
      
      private var _backgroundResults:Array;
      
      private var _cardFaceResults:Array;
      
      public function UseItemResult()
      {
         super();
      }
      
      public static function parseServerResponce(param1:Object) : UseItemResult
      {
         var itemResult:UseItemResult = null;
         var bufferResponces:Array = null;
         var bufferObj:Object = null;
         var br:BufferItemResult = null;
         var damageResponces:Array = null;
         var damageObj:Object = null;
         var dr:AbstractItemResult = null;
         var catchResponces:Array = null;
         var catchObj:Object = null;
         var cr:AbstractItemResult = null;
         var barrageObj:Object = null;
         var barrageR:BarrageResult = null;
         var styleObj:Object = null;
         var loadingStyleR:LoadingStyleResult = null;
         var bgObj:Object = null;
         var bgR:BackgroundResult = null;
         var cardFaceObj:Object = null;
         var cardFaceR:CardFaceResult = null;
         var userTitles:Array = null;
         var serverResponce:Object = param1;
         if(serverResponce == null)
         {
            return null;
         }
         itemResult = new UseItemResult();
         if(serverResponce.buffrs != undefined && serverResponce.buffrs.length > 0)
         {
            bufferResponces = serverResponce.buffrs;
            itemResult._bufferResults = [];
            for each(bufferObj in bufferResponces)
            {
               br = BufferItemResult.parseServerResponce(bufferObj);
               itemResult._bufferResults.push(br);
            }
         }
         if(serverResponce.bomrs != undefined && serverResponce.bomrs.length > 0)
         {
            damageResponces = serverResponce.bomrs;
            itemResult._damageResults = [];
            for each(damageObj in damageResponces)
            {
               dr = DamageItemResult.parseServerResponce(damageObj);
               itemResult._damageResults.push(dr);
            }
         }
         if(serverResponce.catchrs != undefined && serverResponce.catchrs.length > 0)
         {
            catchResponces = serverResponce.catchrs;
            itemResult._catchResults = [];
            for each(catchObj in catchResponces)
            {
               cr = CatchItemResult.parseServerResponce(catchObj);
               itemResult._catchResults.push(cr);
            }
         }
         itemResult._barrageResults = [];
         if(serverResponce.danmurs != undefined)
         {
            for each(barrageObj in serverResponce.danmurs)
            {
               barrageR = BarrageResult.parseServerResponce(barrageObj);
               itemResult._barrageResults.push(barrageR);
            }
         }
         itemResult._loadingStyleResults = [];
         if(serverResponce.honorPosters != undefined)
         {
            for each(styleObj in serverResponce.honorPosters)
            {
               loadingStyleR = LoadingStyleResult.parseServerResponse(styleObj);
               itemResult._loadingStyleResults.push(loadingStyleR);
            }
         }
         itemResult._backgroundResults = [];
         if(serverResponce.backGround != undefined)
         {
            for each(bgObj in serverResponce.backGround)
            {
               bgR = BackgroundResult.parseServerResponse(bgObj);
               itemResult._backgroundResults.push(bgR);
            }
         }
         itemResult._cardFaceResults = [];
         if(serverResponce.cardSurface != undefined)
         {
            for each(cardFaceObj in serverResponce.cardSurface)
            {
               cardFaceR = CardFaceResult.parseServerResponse(cardFaceObj);
               itemResult._cardFaceResults.push(cardFaceR);
            }
         }
         itemResult._petTitleResults = [];
         if(serverResponce.userTitles != undefined)
         {
            userTitles = serverResponce.userTitles;
            userTitles.forEach(function(param1:Object, param2:int, param3:*):*
            {
               var _loc4_:PetTitleResult = PetTitleResult.parseServerResponce(param1);
               itemResult._petTitleResults.push(_loc4_);
            });
         }
         return itemResult;
      }
      
      public function get bufferResults() : Array
      {
         return this._bufferResults;
      }
      
      public function get damageResults() : Array
      {
         return this._damageResults;
      }
      
      public function get catchResults() : Array
      {
         return this._catchResults;
      }
      
      public function get barrageResults() : Array
      {
         return this._barrageResults;
      }
      
      public function get loadingStyleResults() : Array
      {
         return this._loadingStyleResults;
      }
      
      public function get backgroundResults() : Array
      {
         return this._backgroundResults;
      }
      
      public function get cardFaceResults() : Array
      {
         return this._cardFaceResults;
      }
      
      public function get petTitleResults() : Array
      {
         return this._petTitleResults.concat();
      }
   }
}

