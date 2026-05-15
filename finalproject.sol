// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Finalproject {

    address public owner;
    bool public votingActive;

    // -----------------------------
    // STRUCT
    // -----------------------------
    struct Candidate {
        uint256 number;
        string name;
        uint256 voteCount;
    }

    struct CandidateInfo {
    uint id;
    string name;
    }

    // -----------------------------
    // STORAGE
    // -----------------------------
    Candidate[] public candidateList;

    mapping(uint256 => bool) public numberExists;
    mapping(address => bool) public hasVoted;

    // -----------------------------
    // EVENTS
    // -----------------------------
    event Voted(address indexed voter, uint256 candidateNumber);
    event VotingStatusChanged(bool status);
    event CandidateRegistered(uint256 number, string name);

    // -----------------------------
    // CONSTRUCTOR
    // -----------------------------
    constructor() {
        owner = msg.sender;
        votingActive = true;
    }

    // -----------------------------
    // MODIFIER
    // -----------------------------
    modifier onlyOwner() {
        require(msg.sender == owner, "You are not the owner");
        _;
    }

    // -----------------------------
    // REGISTER CANDIDATE
    // -----------------------------
    function registerCandidate(
        uint256 _number,
        string memory _name
    ) public onlyOwner {

        require(!numberExists[_number], "Number already used");
        require(bytes(_name).length > 0, "Name cannot be empty");

        candidateList.push(
            Candidate(_number, _name, 0)
        );

        numberExists[_number] = true;

        emit CandidateRegistered(_number, _name);
    }

    // -----------------------------
    // VOTE
    // -----------------------------
    function vote(uint256 _number) public {

        require(votingActive, "Voting is currently closed");
        require(!hasVoted[msg.sender], "You have already voted");
        require(numberExists[_number], "Candidate not found");

        for(uint256 i = 0; i < candidateList.length; i++) {

            if(candidateList[i].number == _number) {

                candidateList[i].voteCount += 1;

                break;
            }
        }

        hasVoted[msg.sender] = true;

        emit Voted(msg.sender, _number);
    }

    // -----------------------------
    // OPEN / CLOSE VOTING
    // -----------------------------
    function toggleVoting() public onlyOwner {

        votingActive = !votingActive;

        emit VotingStatusChanged(votingActive);
    }

    // -----------------------------
    // FIND WINNER
    // -----------------------------
    function winner()
        public
        view
        returns(
            string memory winnerName,
            uint256 winnerVote
        )
    {

        uint256 highestVotes = 0;

        for(uint256 i = 0; i < candidateList.length; i++) {

            if(candidateList[i].voteCount > highestVotes) {

                highestVotes = candidateList[i].voteCount;

                winnerName = candidateList[i].name;

                winnerVote = candidateList[i].voteCount;
            }
        }
    }

    // -----------------------------
    // GET ALL CANDIDATES
    // -----------------------------
    
    function getAllCandidatesBfVote()
    public
    view
    returns (CandidateInfo[] memory) 
    {
        CandidateInfo[] memory result = new CandidateInfo[](candidateList.length);
        for (uint i = 0; i < candidateList.length; i++) {
            result[i] = CandidateInfo({
                id: candidateList[i].number,
                name: candidateList[i].name
        });
        
        }   
        return result;
    }
    
    function getAllCandidatesAtVote()
    public
    view
    returns (Candidate[] memory){
        return candidateList;
    }
    // -----------------------------
    // GET SCORE BY NUMBER
    // -----------------------------
    function getVoteCount(uint256 _number)
        public
        view
        returns(uint256)
    {

        for(uint256 i = 0; i < candidateList.length; i++) {

            if(candidateList[i].number == _number) {

                return candidateList[i].voteCount;
            }
        }

        return 0;
    }
}