package GameUI.AsUILogic.Task
{
   import Common.API;
   import Common.BaseUI._qh4440;
   import Common.BaseUI._sh830;
   import Common.BaseUI._th143;
   import Common.Define._np3938;
   import Common.Define._vc2739;
   import Common.MessageID._ek3774;
   import Common.MessageID._wk5238;
   import Common._ff2940;
   import Common._xd4638;
   import DataSystem.DataTable;
   import GameUI.AsUILogic._ec1045;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.Event;
   import flash.utils.getQualifiedClassName;
   import flash.geom.Point;
   import org.aswing.JButton;
   import org.aswing.JPanel;
   import org.aswing.JTabbedPane;
   import org.aswing.event.AWEvent;
   import org.aswing.ext.MultilineLabel;
   
   public class _ok3453 extends _qh4440
   {
      
      private static var _self:_ok3453 = null;
      
      private var _clipItem1:Sprite;
      
      private var _clipItem2:Sprite;
      
      private var _clipItem3:Sprite;
      
      private var _clipItem4:Sprite;
      
      public var _type:int;
      
      private var _jbtnAmiSend1:JButton;
      
      private var _jbtnAmiSend3:JButton;
      
      private var _jbtnAmiSend2:JButton;
      
      private var _jpanelBack1:JPanel;
      
      private var _jpanelBack2:JPanel;
      
      private var _jpanelBack4:JPanel;
      
      private var _jpanelBack3:JPanel;
      
      private var _itemConfig1:String;
      
      private var _itemConfig2:String;
      
      private var _itemConfig3:String;
      
      private var _itemConfig4:String;
      
      private var _amiSendAry:Array;
      
      public var _taskID:int;

      private var localTaskPending:Boolean = false;

      private var localTaskPointerDown:Boolean = false;
      
      public function _ok3453()
      {
         super(_ec1045._ok3453);
      }
      
      public static function getInstance() : _ok3453
      {
         if(_self == null)
         {
            _self = new _ok3453();
         }
         return _self;
      }
      
      private function _uk2202(param1:MouseEvent) : void
      {
         API.TipShow._xe940();
      }
      
      private function _hm3028() : void
      {
         var _loc2_:Object = null;
         this._jbtnAmiSend1.setVisible(false);
         this._jbtnAmiSend2.setVisible(false);
         this._jbtnAmiSend3.setVisible(false);
         var _loc1_:int = 0;
         while(_loc1_ < this._amiSendAry.length)
         {
            _loc2_ = this._amiSendAry[_loc1_];
            if(!(_loc2_["Send"] == 0 || this._type != _vc2739.Task_Answer_Progress))
            {
               if(_loc1_ == 0)
               {
                  this._jbtnAmiSend1.setVisible(true);
               }
               if(_loc1_ == 1)
               {
                  this._jbtnAmiSend2.setVisible(true);
               }
               if(_loc1_ == 2)
               {
                  this._jbtnAmiSend3.setVisible(true);
               }
            }
            _loc1_++;
         }
      }
      
      private function _jv2274(param1:MouseEvent) : void
      {
         if(this._itemConfig3 == null)
         {
            return;
         }
         API.ClientTipMng._le622(this._itemConfig3);
      }
      
      private function _hr4878(param1:DisplayObject) : void
      {
         param1.x = -param1.width / 2;
         param1.y = -param1.height / 2;
         this._clipItem1.addChild(param1);
      }
      
      override protected function onHideUI(param1:_th143) : void
      {
         LittleNinjasClient.RootObject.stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.localTaskPointer,true);
         LittleNinjasClient.RootObject.stage.removeEventListener(MouseEvent.CLICK,this.localTaskPointer,true);
         super.onHideUI(param1);
         API.ClientCommand._mh1943(_np3938.Client_Command_TaskInfo_Hide,{});
         (this._UI._ti3126("btn_Accept") as JButton).removeActionListener(this._kr2754);
         (this._UI._ti3126("btn_Accept") as JButton).removeEventListener(MouseEvent.CLICK,this._kr2754);
         (this._UI._ti3126("btn_Cancel") as JButton).removeActionListener(this._am974);
         this._clipItem1.removeEventListener(MouseEvent.MOUSE_OVER,this._hx3388);
         this._clipItem2.removeEventListener(MouseEvent.MOUSE_OVER,this._kc4563);
         this._clipItem3.removeEventListener(MouseEvent.MOUSE_OVER,this._jv2274);
         this._clipItem4.removeEventListener(MouseEvent.MOUSE_OVER,this._oi1661);
         this._clipItem1.removeEventListener(MouseEvent.MOUSE_OUT,this._uk2202);
         this._clipItem2.removeEventListener(MouseEvent.MOUSE_OUT,this._uk2202);
         this._clipItem3.removeEventListener(MouseEvent.MOUSE_OUT,this._uk2202);
         this._clipItem4.removeEventListener(MouseEvent.MOUSE_OUT,this._uk2202);
         this._jbtnAmiSend1.removeActionListener(this._qn2743);
         this._jbtnAmiSend2.removeActionListener(this._ig246);
         this._jbtnAmiSend3.removeActionListener(this._cx4390);
      }
      
      override protected function onInitLogic() : void
      {
         super.onInitLogic();
         this._amiSendAry = [];
         API.CustomSever._ib4278(_wk5238.SERVER_CUSTOM_TASK_ANSWER,this._kt2138);
      }
      
      override protected function onShowUI(param1:_th143) : void
      {
         var _loc2_:int = 0;
         super.onShowUI(param1);
         this.clear();
         this.localTaskPending = false;
         this.localTaskPointerDown = false;
         LittleNinjasClient.RootObject.stage.addEventListener(MouseEvent.MOUSE_DOWN,this.localTaskPointer,true);
         LittleNinjasClient.RootObject.stage.addEventListener(MouseEvent.CLICK,this.localTaskPointer,true);
         if(this._UI._cb2861 == null)
         {
            return;
         }
         this._taskID = this._UI._cb2861[0];
         this._type = this._UI._cb2861[1];
         (this._UI._ti3126("mlable_TaskName") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Task_" + this._taskID));
         (this._UI._ti3126("mlable_TaskDes") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("TaskDes_" + this._taskID));
         var _loc3_:JButton = this._UI._ti3126("btn_Accept") as JButton;
         var _loc4_:JButton = this._UI._ti3126("btn_Cancel") as JButton;
         if(this._type == _vc2739.Task_Answer_Accept)
         {
            _loc2_ = _xd4638.UNACCEPT;
            _loc3_.setVisible(true);
            _loc3_.setText(API.LanguageManager.GetText("Common_AcceptTask"));
            _loc4_.x = 202;
         }
         else if(this._type == _vc2739.Task_Answer_Progress)
         {
            _loc2_ = _xd4638.ACCEPETED;
            _loc3_.setVisible(false);
            _loc4_.x = 130;
         }
         else
         {
            if(this._type != _vc2739.Task_Answer_Complete)
            {
               return;
            }
            _loc2_ = _xd4638.COMPLETENOTREWARDED;
            _loc3_.setVisible(true);
            _loc3_.setText(API.LanguageManager.GetText("Common_CompleteTask"));
            _loc4_.x = 202;
         }
         var _loc5_:int = API.GameData._sx1758("Binary_Task","ID",this._taskID.toString(),"TaskBaseType");
         var _loc6_:Object = new Object();
         _loc6_["id"] = this._taskID;
         _loc6_["status"] = _loc2_;
         _loc6_["type"] = _loc5_;
         (this._UI._ti3126("mlable_Progress") as MultilineLabel).setHtmlText(_uu4474.getInstance()._vg251(_loc6_,false,this._amiSendAry));
         this._hm3028();
         this._eo650();
         _loc3_.addActionListener(this._kr2754);
         _loc3_.addEventListener(MouseEvent.CLICK,this._kr2754);
         (this._UI._ti3126("btn_Cancel") as JButton).addActionListener(this._am974);
         this._clipItem1.addEventListener(MouseEvent.MOUSE_OVER,this._hx3388);
         this._clipItem2.addEventListener(MouseEvent.MOUSE_OVER,this._kc4563);
         this._clipItem3.addEventListener(MouseEvent.MOUSE_OVER,this._jv2274);
         this._clipItem4.addEventListener(MouseEvent.MOUSE_OVER,this._oi1661);
         this._clipItem1.addEventListener(MouseEvent.MOUSE_OUT,this._uk2202);
         this._clipItem2.addEventListener(MouseEvent.MOUSE_OUT,this._uk2202);
         this._clipItem3.addEventListener(MouseEvent.MOUSE_OUT,this._uk2202);
         this._clipItem4.addEventListener(MouseEvent.MOUSE_OUT,this._uk2202);
         this._jbtnAmiSend1.addActionListener(this._qn2743);
         this._jbtnAmiSend2.addActionListener(this._ig246);
         this._jbtnAmiSend3.addActionListener(this._cx4390);
         API.ClientCommand._mh1943(_np3938.Client_Command_TaskInfo_Show,{});
      }
      
      private function _rf2726(param1:DisplayObject) : void
      {
         param1.x = -param1.width / 2;
         param1.y = -param1.height / 2;
         this._clipItem2.addChild(param1);
      }
      
      private function _hx3388(param1:MouseEvent) : void
      {
         if(this._itemConfig1 == null)
         {
            return;
         }
         API.ClientTipMng._le622(this._itemConfig1);
      }
      
      private function _oi1661(param1:MouseEvent) : void
      {
         if(this._itemConfig4 == null)
         {
            return;
         }
         API.ClientTipMng._le622(this._itemConfig4);
      }
      
      // Some frame skins receive the hit instead of their sibling JButton in
      // Ruffle. Delegate only a complete click inside this dialog's button,
      // never clicks belonging to another window or a disabled control.
      private function localTaskPointer(event:MouseEvent) : void
      {
         var button:JButton = this._UI._ti3126("btn_Accept") as JButton;
         var point:Point = button.globalToLocal(new Point(event.stageX,event.stageY));
         var background:Boolean = getQualifiedClassName(event.target) == "Frame_activeBG";
         var owned:Boolean = this._qt5137 != null && this._qt5137.contains(event.target as DisplayObject);
         var inside:Boolean = point.x >= 0 && point.y >= 0 && point.x < button.getWidth() && point.y < button.getHeight();
         var eligible:Boolean = background && owned && inside && button.isVisible() && button.isEnabled();
         if(background && inside)
         {
            trace("LOCAL_TASK_HIT",this._taskID,event.type,owned,eligible);
         }
         if(event.type == MouseEvent.MOUSE_DOWN)
         {
            this.localTaskPointerDown = eligible;
            return;
         }
         var complete:Boolean = this.localTaskPointerDown && eligible;
         this.localTaskPointerDown = false;
         if(complete)
         {
            this._kr2754(event);
         }
      }

      private function _kr2754(param1:Event) : void
      {
         if(this.localTaskPending || !(this._UI._ti3126("btn_Accept") as JButton).isEnabled())
         {
            return;
         }
         var _loc2_:String = null;
         var _loc5_:DataTable = null;
         var _loc6_:int = 0;
         var _loc7_:JTabbedPane = null;
         if(this._type == _vc2739.Task_Answer_Accept)
         {
            _loc5_ = API.DataSystem.GetTable(API.ObjectFactory.PlayerRoleID + "_TaskAccepted_Rec") as DataTable;
            _loc6_ = int(API.GameData._mu1189("Binary_GameDataConfig","MaxTaskAcceptCount"));
            if(_loc5_ != null && _loc5_.length > _loc6_)
            {
               API.Alert._gl610(API.LanguageManager.GetText("Common_AcceptTaskMax",[_loc6_.toString()]));
               return;
            }
            _loc2_ = API.GameData._sx1758("Binary_Task","ID",this._taskID.toString(),"AcceptNpcConfig");
         }
         else
         {
            if(this._type != _vc2739.Task_Answer_Complete)
            {
               return;
            }
            _loc2_ = API.GameData._sx1758("Binary_Task","ID",this._taskID.toString(),"SubmitNpcConfig");
         }
         if(_loc2_ == null || _loc2_ == "")
         {
            API.Alert._gl610("NPC misi tidak tersedia. Tutup panel dan buka kembali melalui NPC tujuan.");
            return;
         }
         var _loc3_:String = API.ObjectFactory._jw978(_loc2_);
         if(_loc3_ == null)
         {
            this.localTaskPending = true;
            API.SceneSystem.TaskToNpcCfg = _loc2_;
            var localRoute:_ff2940 = new _ff2940();
            localRoute._yi4615(this._taskID);
            localRoute._yi4615(this._type == _vc2739.Task_Answer_Accept ? 0 : 1);
            API.CustomSever._pp4117(_ek3774.CLIENT_CUSTOM_TASK_TRANSNPC,localRoute);
            API.UIManager._bm4182(_ec1045._ok3453);
            API.Alert._gl610("Menuju NPC misi. Setelah tiba, buka percakapan NPC untuk menerima misi atau mengambil hadiah.");
            return;
         }
         if(this._type == _vc2739.Task_Answer_Accept)
         {
            _loc7_ = _su1493.getInstance()._ti3126("tab_Task") as JTabbedPane;
            if(_loc7_ != null)
            {
               _loc7_.setSelectedIndex(0);
            }
         }
         var _loc4_:_ff2940 = new _ff2940();
         _loc4_._yi4615(this._taskID);
         _loc4_._br1313(API.ObjectFactory._hy3520(_loc3_));
         _loc4_._yi4615(this._type);
         this.localTaskPending = true;
         trace("LOCAL_TASK_REQUEST",this._taskID,this._type);
         API.CustomSever._pp4117(_ek3774.CLIENT_CUSTOM_TASK_ANSWER,_loc4_);
         API.UIManager._bm4182(_ec1045._ok3453);
         if(this._taskID == 37629 || this._taskID == 37630 || this._taskID == 37631 || this._taskID == 37632 || this._taskID == 37633)
         {
            API.ClientCommand._mh1943(_np3938.Client_Command_BaseGameGetHomeTask,new Object());
         }
      }
      
      private function _am974(param1:AWEvent) : void
      {
         API.UIManager._bm4182(_ec1045._ok3453);
      }
      
      private function _cp329(param1:DisplayObject) : void
      {
         param1.x = -param1.width / 2;
         param1.y = -param1.height / 2;
         this._clipItem3.addChild(param1);
      }
      
      private function _ka3699(param1:DisplayObject) : void
      {
         param1.x = -param1.width / 2;
         param1.y = -param1.height / 2;
         this._clipItem4.addChild(param1);
      }
      
      private function _qn2743(param1:AWEvent) : void
      {
         if(this._amiSendAry.length >= 1)
         {
            _uu4474.getInstance()._vv871(this._amiSendAry[0]);
            API.UIManager._bm4182(_ec1045._ok3453);
         }
      }
      
      private function clear() : void
      {
         (this._UI._ti3126("mlable_TaskName") as MultilineLabel).setText("");
         (this._UI._ti3126("mlable_TaskDes") as MultilineLabel).setText("");
         (this._UI._ti3126("mlable_Progress") as MultilineLabel).setText("");
         (this._UI._ti3126("tf_Exp") as MultilineLabel).setText("");
         (this._UI._ti3126("tf_Other") as MultilineLabel).setText("");
         (this._UI._ti3126("tf_Stone") as MultilineLabel).setText("");
         API.ViewTool.CleanDisplayContainer(this._clipItem1);
         API.ViewTool.CleanDisplayContainer(this._clipItem2);
         API.ViewTool.CleanDisplayContainer(this._clipItem3);
         API.ViewTool.CleanDisplayContainer(this._clipItem4);
         (this._UI._ti3126("mlable_Item1") as MultilineLabel).setText("");
         (this._UI._ti3126("mlable_Item2") as MultilineLabel).setText("");
         (this._UI._ti3126("mlable_Item3") as MultilineLabel).setText("");
         (this._UI._ti3126("mlable_Item4") as MultilineLabel).setText("");
      }
      
      private function _ig246(param1:AWEvent) : void
      {
         if(this._amiSendAry.length >= 2)
         {
            _uu4474.getInstance()._vv871(this._amiSendAry[1]);
            API.UIManager._bm4182(_ec1045._ok3453);
         }
      }
      
      override protected function onInitUI() : void
      {
         super.onInitUI();
         this._jpanelBack1 = this._UI._ti3126("panel_ItemBack1") as JPanel;
         this._jpanelBack2 = this._UI._ti3126("panel_ItemBack2") as JPanel;
         this._jpanelBack3 = this._UI._ti3126("panel_ItemBack3") as JPanel;
         this._jpanelBack4 = this._UI._ti3126("panel_ItemBack4") as JPanel;
         this._jbtnAmiSend1 = this._ti3126("btn_Send1") as JButton;
         this._jbtnAmiSend2 = this._ti3126("btn_Send2") as JButton;
         this._jbtnAmiSend3 = this._ti3126("btn_Send3") as JButton;
         this._clipItem1 = new Sprite();
         var _loc1_:JPanel = this._UI._ti3126("panel_Item1") as JPanel;
         this._clipItem1.x = _loc1_.width / 2;
         this._clipItem1.y = _loc1_.height / 2;
         _loc1_.addChild(this._clipItem1);
         this._clipItem2 = new Sprite();
         var _loc2_:JPanel = this._UI._ti3126("panel_Item2") as JPanel;
         this._clipItem2.x = _loc2_.width / 2;
         this._clipItem2.y = _loc2_.height / 2;
         _loc2_.addChild(this._clipItem2);
         this._clipItem3 = new Sprite();
         var _loc3_:JPanel = this._UI._ti3126("panel_Item3") as JPanel;
         this._clipItem3.x = _loc3_.width / 2;
         this._clipItem3.y = _loc3_.height / 2;
         _loc3_.addChild(this._clipItem3);
         this._clipItem4 = new Sprite();
         var _loc4_:JPanel = this._UI._ti3126("panel_Item4") as JPanel;
         this._clipItem4.x = _loc4_.width / 2;
         this._clipItem4.y = _loc4_.height / 2;
         _loc4_.addChild(this._clipItem4);
      }
      
      private function _cx4390(param1:AWEvent) : void
      {
         if(this._amiSendAry.length >= 3)
         {
            _uu4474.getInstance()._vv871(this._amiSendAry[2]);
            API.UIManager._bm4182(_ec1045._ok3453);
         }
      }
      
      private function _kt2138(param1:Object) : void
      {
         var _loc2_:int = int(param1["0"]);
         var _loc3_:int = int(param1["1"]);
         API.UIManager._bm4182(_ec1045._ok3453);
         API.UIManager._na3677(_ec1045._ok3453,_sh830.DM_FRAMEUI,[_loc2_,_loc3_]);
      }
      
      override protected function onDestroyUI(param1:_th143) : void
      {
         super.onDestroyUI(param1);
      }
      
      private function _kc4563(param1:MouseEvent) : void
      {
         if(this._itemConfig2 == null)
         {
            return;
         }
         API.ClientTipMng._le622(this._itemConfig2);
      }
      
      private function _eo650() : void
      {
         var _loc2_:Object = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:Array = null;
         var _loc9_:Array = null;
         var _loc10_:int = 0;
         var _loc11_:String = null;
         var _loc12_:Array = null;
         var _loc13_:int = 0;
         var _loc14_:String = null;
         var _loc15_:String = null;
         var _loc1_:int = this._taskID;
         _loc2_ = API.GameData._wm4929("Binary_Task","ID",_loc1_.toString());
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_["RewardExp"] != "0")
         {
            (this._UI._ti3126("tf_Exp") as MultilineLabel).setText(_loc2_["RewardExp"]);
         }
         else
         {
            (this._UI._ti3126("tf_Exp") as MultilineLabel).setText("");
         }
         (this._UI._ti3126("mlable_Other") as MultilineLabel).setText(API.LanguageManager.GetText("Common_Value"));
         (this._UI._ti3126("tf_Other") as MultilineLabel).setText("");
         if(_loc2_["RewardEngry"] != "0")
         {
            (this._UI._ti3126("mlable_Other") as MultilineLabel).setText(API.LanguageManager.GetText("Common_Engry"));
            (this._UI._ti3126("tf_Other") as MultilineLabel).setText(_loc2_["RewardEngry"]);
         }
         if(_loc2_["RewardMoney"] != "0")
         {
            _loc4_ = _loc2_["RewardMoney"];
            _loc5_ = _loc4_.split(";");
            _loc6_ = 0;
            while(_loc6_ < _loc5_.length)
            {
               _loc7_ = _loc5_[_loc6_];
               if(!(_loc7_ == null || _loc7_ == ""))
               {
                  _loc8_ = _loc7_.split(",");
                  if(int(_loc8_[0]) == _xd4638.CapitalType_0)
                  {
                     (this._UI._ti3126("tf_Stone") as MultilineLabel).setText(_loc8_[1]);
                  }
                  else
                  {
                     (this._UI._ti3126("mlable_Other") as MultilineLabel).setText(API.LanguageManager.GetText("Common_Money" + _loc8_[0]));
                     (this._UI._ti3126("tf_Other") as MultilineLabel).setText(_loc8_[1]);
                  }
               }
               _loc6_++;
            }
         }
         if(_loc2_["RewardHono"] != "0")
         {
            (this._UI._ti3126("mlable_Other") as MultilineLabel).setText(API.LanguageManager.GetText("Common_Hornor"));
            (this._UI._ti3126("tf_Other") as MultilineLabel).setText(_loc2_["RewardHono"]);
         }
         API.ViewTool.CleanDisplayContainer(this._clipItem1);
         API.ViewTool.CleanDisplayContainer(this._clipItem2);
         API.ViewTool.CleanDisplayContainer(this._clipItem3);
         API.ViewTool.CleanDisplayContainer(this._clipItem4);
         var _loc3_:String = _loc2_["RewardItem"];
         this._jpanelBack1.setVisible(false);
         this._jpanelBack2.setVisible(false);
         this._jpanelBack3.setVisible(false);
         this._jpanelBack4.setVisible(false);
         if(_loc3_ != "0")
         {
            _loc9_ = _loc3_.split(";");
            _loc10_ = 0;
            while(_loc10_ < _loc9_.length)
            {
               _loc11_ = _loc9_[_loc10_];
               _loc12_ = _loc11_.split(",");
               _loc13_ = int(_loc12_[1]);
               _loc14_ = "mlable_Item" + (_loc10_ + 1).toString();
               if(_loc13_ > 1)
               {
                  (this._UI._ti3126(_loc14_) as MultilineLabel).setText(_loc13_.toString());
               }
               else
               {
                  (this._UI._ti3126(_loc14_) as MultilineLabel).setText("");
               }
               _loc15_ = API.ClientObjectFactory._if5021(_loc12_[0],"ResourceID");
               if(_loc10_ == 0)
               {
                  this._jpanelBack1.setVisible(true);
                  this._itemConfig1 = _loc12_[0];
                  API.SourceBmpSystem._ke3803(_loc15_,this._hr4878);
               }
               else if(_loc10_ == 1)
               {
                  this._jpanelBack2.setVisible(true);
                  this._itemConfig2 = _loc12_[0];
                  API.SourceBmpSystem._ke3803(_loc15_,this._rf2726);
               }
               else if(_loc10_ == 2)
               {
                  this._jpanelBack3.setVisible(true);
                  this._itemConfig3 = _loc12_[0];
                  API.SourceBmpSystem._ke3803(_loc15_,this._cp329);
               }
               else if(_loc10_ == 3)
               {
                  this._jpanelBack4.setVisible(true);
                  this._itemConfig4 = _loc12_[0];
                  API.SourceBmpSystem._ke3803(_loc15_,this._ka3699);
               }
               _loc10_++;
            }
         }
      }
   }
}

