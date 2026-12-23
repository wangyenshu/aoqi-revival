// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.petexppool.controller
{
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.dt.mvc.Controller;
   
   public class PEPController extends Controller
   {
      
      private static var sInstance:PEPController = null;
      
      private var _model:PEPModel;
      
      private var _client:PEPClient;
      
      public function PEPController()
      {
         super();
         this._client = new PEPClient();
         this._model = new PEPModel();
      }
      
      public static function instance() : PEPController
      {
         if(sInstance == null)
         {
            sInstance = new PEPController();
         }
         return sInstance;
      }
      
      public function init(param1:Function) : void
      {
         var callback:Function = param1;
         this._client.getInfo(function(param1:*):*
         {
            _model.parseInfo(param1);
            ActUtil.applyCallback(callback);
         });
      }
      
      public function switchExp(param1:*, param2:Function) : void
      {
         var cv:* = param1;
         var callback:Function = param2;
         this._client.switchExp({"cv":cv},function(param1:*):*
         {
            _model.handleSwitch(param1);
            ActUtil.applyCallback(callback);
         });
      }
      
      public function levelUp(param1:int, param2:String, param3:Function) : void
      {
         var pid:int = param1;
         var type:String = param2;
         var callback:Function = param3;
         this._client.levelUp({
            "pid":pid,
            "type":type
         },function(param1:*):*
         {
            _model.handleUseExp(param1);
            ActUtil.applyCallback(callback);
         });
      }
      
      public function getModel() : PEPModel
      {
         return this._model;
      }
   }
}

