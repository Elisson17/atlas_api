class Api::V1::CardsController < Api::V1::BaseController
  before_action :set_column, only: %i[index create]
  before_action :set_card, only: %i[show update destroy move]
  before_action -> { authorize_board_access!(@board) }

  def index
    @cards = @column.cards.includes(:labels, :creator, :assignee)
  end

  def show; end

  def create
    @card = @column.cards.build(card_params)
    @card.creator = current_user

    if @card.save
      ActivityTracker.track(card: @card, user: current_user, action: :card_created)
      BoardChannel.broadcast_to(@board, { type: "card_created", column_id: @column.id, card: { id: @card.id, title: @card.title, position: @card.position } })
      render :show, status: :created
    else
      render json: { errors: @card.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    tracked_fields = @card.attributes.slice("title", "description", "priority", "assignee_id", "due_date", "start_date")

    if @card.update(card_params)
      changes = tracked_fields.each_with_object({}) do |(field, old_val), hash|
        new_val = @card.send(field)
        hash[field] = [ old_val, new_val ] if old_val != new_val
      end

      ActivityTracker.track_changes(card: @card, user: current_user, changes: changes) if changes.any?
      assignee = @card.assignee
      BoardChannel.broadcast_to(@board, {
        type: "card_updated",
        card: {
          id: @card.id,
          title: @card.title,
          column_id: @card.column_id,
          priority: @card.priority,
          due_date: @card.due_date,
          assignee: assignee ? { id: assignee.id, username: assignee.username, first_name: assignee.first_name, last_name: assignee.last_name, avatar_url: assignee.avatar_url } : nil
        }
      })
      render :show
    else
      render json: { errors: @card.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @card.destroy!
    BoardChannel.broadcast_to(@board, { type: "card_deleted", card_id: @card.id, column_id: @card.column_id })
    render json: { message: "Card deleted" }, status: :ok
  end

  def move
    from_column = @card.column
    to_column = Column.find(params[:column_id])
    target_position = params[:position].to_i

    if @card.update(card_params)
      ActivityTracker.track(
        card: @card, user: current_user, action: :card_moved,
        metadata: {
          from_column: from_column.name, to_column: to_column.name,
          from_column_id: from_column.id, to_column_id: to_column.id
        }
      )
      BoardChannel.broadcast_to(@board, { type: "card_moved", card: { id: @card.id, column_id: to_column.id, position: target_position } })
      render :show
    else
      render json: { errors: @card.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_column
    @column = Column.find(params[:column_id])
    @board = @column.board
  end

  def set_card
    @card = Card.includes(:labels, :creator, :assignee, :column, :comments, attachments_attachments: :blob).find(params[:id])
    @board = @card.board
  end

  def card_params
    params.require(:card).permit(:title, :description, :priority, :assignee_id, :start_date, :due_date, :position, :column_id)
  end
end
